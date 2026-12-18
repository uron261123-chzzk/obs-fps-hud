--[[
  FPS HUD (오버워치2 & 에이펙스 레전드 HUD 이동기)
  OBS Studio 전용 Lua 스크립트

  기능:
  - 우측 하단 스킬·무기·총알 영역을 복제(중첩 장면)하여 좌측 하단 체력바 위로 표시
  - 오버워치2 / 에이펙스 레전드(무기·총알 / 수류탄 포함 전체) 1클릭 프리셋 지원
  - 원본 게임 캡처 소스에 필터를 건드리지 않으므로 메인 방송 화면에 영향 없음
  - 둥근 카드/프레임 스타일(4종 테마) & 가장자리 페더링(부드럽게/강하게) 자유 전환
  - 위치, 크기, 자르기 영역, 투명도 실시간 미세 조정
  - OBS 단축키로 표시 ON/OFF, 스타일 전환, 게임 프리셋 전환 지원
--]]

local obs = obslua

-- 내부 관리용 OBS 소스/장면/필터 이름
local INTERNAL_CROP_SCENE   = "[FPS HUD 내부] 게임크롭"
local INTERNAL_FRAME_SOURCE = "[FPS HUD 내부] 카드 프레임"
local WIDGET_SCENE          = "[FPS HUD] 스킬·총알 위젯"

local FILTER_CROP           = "FPS HUD 영역 자르기"
local FILTER_MASK           = "FPS HUD 스타일 마스크"
local FILTER_COLOR          = "FPS HUD 투명도/선명도"
local FILTER_WIDGET_CROP    = "FPS HUD 위젯 크기 자르기"

-- 프레임 PNG 비율 상수 (assets/frame_*.png: 1040x360, 내부 컷아웃: 980x300, 패딩: 30)
local ASSET_INNER_W = 980.0
local ASSET_INNER_H = 300.0
local ASSET_PAD     = 30.0

-- 게임별 프리셋 (1920x1080 기준)
local PRESETS = {
    ow2 = {
        label       = "오버워치2 (스킬·총알)",
        crop_x      = 1410,
        crop_y      = 920,
        crop_w      = 490,
        crop_h      = 155,
        pos_x       = 40,
        pos_y       = 755,
        scale_pct   = 85,
        frame_theme = "overwatch",
    },
    apex_weapon = {
        label       = "에이펙스 레전드 (무기·총알)",
        crop_x      = 1495,
        crop_y      = 940,
        crop_w      = 405,
        crop_h      = 130,
        pos_x       = 24,
        pos_y       = 620,
        scale_pct   = 90,
        frame_theme = "apex",
    },
    apex_full = {
        label       = "에이펙스 레전드 (수류탄·무기·총알 전체)",
        crop_x      = 1290,
        crop_y      = 940,
        crop_w      = 610,
        crop_h      = 130,
        pos_x       = 24,
        pos_y       = 635,
        scale_pct   = 78,
        frame_theme = "apex",
    },
}

local PRESET_ORDER = { "ow2", "apex_weapon", "apex_full" }

-- 기본값 (1920x1080 오버워치2 기준)
local DEFAULTS = {
    game_preset   = "ow2",
    game_source   = "",
    target_scene  = "__CURRENT__",
    style         = "card",       -- card | feather_soft | feather_strong | none
    frame_theme   = "overwatch",  -- overwatch | apex | glass | minimal
    hud_opacity   = 98,           -- 30 ~ 100 (%)
    hud_contrast  = 0.05,         -- -0.30 ~ 0.50
    crop_x        = PRESETS.ow2.crop_x,
    crop_y        = PRESETS.ow2.crop_y,
    crop_w        = PRESETS.ow2.crop_w,
    crop_h        = PRESETS.ow2.crop_h,
    pos_x         = PRESETS.ow2.pos_x,
    pos_y         = PRESETS.ow2.pos_y,
    scale_pct     = PRESETS.ow2.scale_pct,
}

-- 현재 스크립트 설정 상태
local cfg = {}
for k, v in pairs(DEFAULTS) do
    cfg[k] = v
end

-- 위치/크기 슬라이더 변경 감지용 (마우스로 드래그한 위치를 보존하기 위함)
local last_applied_pos = {
    pos_x     = nil,
    pos_y     = nil,
    scale_pct = nil,
}

-- 현재 설정 객체 참조 (초기화 버튼 및 단축키 전환 시 저장용)
local current_settings = nil

-- 단축키 ID
local hotkey_toggle_id = obs.OBS_INVALID_HOTKEY_ID
local hotkey_style_id  = obs.OBS_INVALID_HOTKEY_ID
local hotkey_preset_id = obs.OBS_INVALID_HOTKEY_ID

--------------------------------------------------------------------------------
-- 유틸리티 함수
--------------------------------------------------------------------------------

local ALIGN_TOP_LEFT = (obs.OBS_ALIGN_TOP or 4) + (obs.OBS_ALIGN_LEFT or 1)
local ALIGN_CENTER   = obs.OBS_ALIGN_CENTER or 0

local function is_internal_name(name)
    return name == INTERNAL_CROP_SCENE
        or name == INTERNAL_FRAME_SOURCE
        or name == WIDGET_SCENE
end

local function has_video_flag(flags)
    if bit and bit.band then
        return bit.band(flags, obs.OBS_SOURCE_VIDEO) ~= 0
    end
    return (flags % 2) == 1
end

local function populate_source_list(p_game)
    obs.obs_property_list_clear(p_game)
    obs.obs_property_list_add_string(p_game, "-- 게임 캡처 소스를 선택하세요 --", "")
    local sources = obs.obs_enum_sources()
    if sources ~= nil then
        for _, src in ipairs(sources) do
            local name = obs.obs_source_get_name(src)
            local flags = obs.obs_source_get_output_flags(src)
            if has_video_flag(flags) and not is_internal_name(name) then
                obs.obs_property_list_add_string(p_game, name, name)
            end
        end
        obs.source_list_release(sources)
    end
end

local function populate_scene_list(p_scene)
    obs.obs_property_list_clear(p_scene)
    obs.obs_property_list_add_string(p_scene, "현재 보고 있는 장면 (자동)", "__CURRENT__")
    local scenes = obs.obs_frontend_get_scenes()
    if scenes ~= nil then
        for _, sc_src in ipairs(scenes) do
            local name = obs.obs_source_get_name(sc_src)
            if not is_internal_name(name) then
                obs.obs_property_list_add_string(p_scene, name, name)
            end
        end
        obs.source_list_release(scenes)
    end
end

local function get_asset_path(filename)
    local base = script_path()
    base = base:gsub("\\", "/")
    if base:sub(-1) ~= "/" then
        base = base .. "/"
    end
    return base .. "assets/" .. filename
end

local function get_canvas_size()
    local ovi = obs.obs_video_info()
    if obs.obs_get_video_info(ovi) and ovi.base_width > 0 and ovi.base_height > 0 then
        return ovi.base_width, ovi.base_height
    end
    return 1920, 1080
end

local function compute_padding(crop_w, crop_h)
    local pad_x = math.max(4, math.floor(crop_w * ASSET_PAD / ASSET_INNER_W + 0.5))
    local pad_y = math.max(4, math.floor(crop_h * ASSET_PAD / ASSET_INNER_H + 0.5))
    return pad_x, pad_y
end

local function resolve_target_scene_name()
    if cfg.target_scene and cfg.target_scene ~= "" and cfg.target_scene ~= "__CURRENT__" then
        return cfg.target_scene
    end
    local cur_src = obs.obs_frontend_get_current_scene()
    if cur_src ~= nil then
        local name = obs.obs_source_get_name(cur_src)
        obs.obs_source_release(cur_src)
        if name and not is_internal_name(name) then
            return name
        end
    end
    return nil
end

-- 필터 가져오기 또는 생성 (v2 우선, 구버전 OBS 대비 v1 폴백)
local function get_or_create_filter(parent_src, filter_name, primary_id, fallback_id)
    local filter = obs.obs_source_get_filter_by_name(parent_src, filter_name)
    if filter ~= nil then
        return filter, obs.obs_source_get_id(filter)
    end

    local settings = obs.obs_data_create()
    filter = obs.obs_source_create_private(primary_id, filter_name, settings)
    local used_id = primary_id
    if filter == nil and fallback_id ~= nil then
        filter = obs.obs_source_create_private(fallback_id, filter_name, settings)
        used_id = fallback_id
    end
    obs.obs_data_release(settings)

    if filter ~= nil then
        obs.obs_source_filter_add(parent_src, filter)
    end
    return filter, used_id
end

-- 장면 가져오기 또는 생성 (반환값: scene_src (owned), scene (borrowed))
local function get_or_create_scene(scene_name)
    local src = obs.obs_get_source_by_name(scene_name)
    if src ~= nil then
        local sc = obs.obs_scene_from_source(src)
        if sc ~= nil then
            return src, sc
        end
        obs.obs_source_release(src)
        return nil, nil
    end

    local created_scene = obs.obs_scene_create(scene_name)
    if created_scene == nil then
        return nil, nil
    end
    -- obs_scene_get_source는 borrowed이므로 이름으로 다시 owned 참조 획득 후 scene 참조 해제
    local owned_src = obs.obs_get_source_by_name(scene_name)
    obs.obs_scene_release(created_scene)
    if owned_src == nil then
        return nil, nil
    end
    return owned_src, obs.obs_scene_from_source(owned_src)
end

--------------------------------------------------------------------------------
-- 핵심 HUD 구성 & 업데이트 로직
--------------------------------------------------------------------------------

local function apply_crop_scene_filters(crop_scene_src)
    -- 1) 자르기/덧대기 필터 (절대 좌표 모드: left, top, cx, cy)
    local crop_filter = get_or_create_filter(crop_scene_src, FILTER_CROP, "crop_filter", nil)
    if crop_filter ~= nil then
        local s = obs.obs_data_create()
        obs.obs_data_set_bool(s, "relative", false)
        obs.obs_data_set_int(s, "left", cfg.crop_x)
        obs.obs_data_set_int(s, "top", cfg.crop_y)
        obs.obs_data_set_int(s, "cx", cfg.crop_w)
        obs.obs_data_set_int(s, "cy", cfg.crop_h)
        obs.obs_source_update(crop_filter, s)
        obs.obs_source_set_enabled(crop_filter, true)
        obs.obs_data_release(s)
        obs.obs_source_release(crop_filter)
    end

    -- 2) 이미지 마스크/혼합 필터 (둥근 카드 or 페더링)
    local mask_filter, mask_id = get_or_create_filter(crop_scene_src, FILTER_MASK, "mask_filter_v2", "mask_filter")
    if mask_filter ~= nil then
        local mask_file = nil
        if cfg.style == "card" then
            mask_file = "mask_rounded.png"
        elseif cfg.style == "feather_soft" then
            mask_file = "mask_feather_soft.png"
        elseif cfg.style == "feather_strong" then
            mask_file = "mask_feather_strong.png"
        end

        if mask_file ~= nil then
            local s = obs.obs_data_create()
            obs.obs_data_set_string(s, "type", "mask_alpha_filter.effect")
            obs.obs_data_set_string(s, "image_path", get_asset_path(mask_file))
            obs.obs_data_set_bool(s, "stretch", true)
            obs.obs_data_set_int(s, "color", 0xFFFFFF)
            if mask_id == "mask_filter_v2" then
                obs.obs_data_set_double(s, "opacity", 1.0)
            else
                obs.obs_data_set_int(s, "opacity", 100)
            end
            obs.obs_source_update(mask_filter, s)
            obs.obs_source_set_enabled(mask_filter, true)
            obs.obs_data_release(s)
        else
            obs.obs_source_set_enabled(mask_filter, false)
        end
        obs.obs_source_release(mask_filter)
    end

    -- 3) 색상 보정 필터 (투명도 & 대비 미세 보정)
    local color_filter, color_id = get_or_create_filter(crop_scene_src, FILTER_COLOR, "color_filter_v2", "color_filter")
    if color_filter ~= nil then
        local s = obs.obs_data_create()
        if color_id == "color_filter_v2" then
            obs.obs_data_set_double(s, "opacity", cfg.hud_opacity / 100.0)
        else
            obs.obs_data_set_int(s, "opacity", cfg.hud_opacity)
        end
        obs.obs_data_set_double(s, "contrast", cfg.hud_contrast)
        obs.obs_source_update(color_filter, s)
        local need_color = (cfg.hud_opacity < 100) or (math.abs(cfg.hud_contrast) > 0.001)
        obs.obs_source_set_enabled(color_filter, need_color)
        obs.obs_data_release(s)
        obs.obs_source_release(color_filter)
    end
end

local function get_or_create_frame_source()
    local frame_file = "frame_glass.png"
    if cfg.frame_theme == "overwatch" then
        frame_file = "frame_overwatch.png"
    elseif cfg.frame_theme == "apex" then
        frame_file = "frame_apex.png"
    elseif cfg.frame_theme == "minimal" then
        frame_file = "frame_minimal.png"
    end

    local path = get_asset_path(frame_file)
    local frame_src = obs.obs_get_source_by_name(INTERNAL_FRAME_SOURCE)
    local s = obs.obs_data_create()
    obs.obs_data_set_string(s, "file", path)
    obs.obs_data_set_bool(s, "unload", false)

    if frame_src == nil then
        frame_src = obs.obs_source_create("image_source", INTERNAL_FRAME_SOURCE, s, nil)
    else
        obs.obs_source_update(frame_src, s)
    end
    obs.obs_data_release(s)
    return frame_src
end

-- 전체 HUD 위젯 생성 또는 업데이트
-- create_if_missing: true면 위젯 장면/소스가 없을 때 새로 생성 (버튼 클릭 시)
-- force_transform: true면 배치 위치/크기 슬라이더 값을 강제 반영
local function sync_hud_widget(create_if_missing, force_transform)
    if not cfg.game_source or cfg.game_source == "" or is_internal_name(cfg.game_source) then
        if create_if_missing then
            obs.script_log(obs.LOG_WARNING, "[FPS HUD] 먼저 '게임 캡처 소스'를 선택해주세요.")
        end
        return false
    end

    -- 아직 생성된 적이 없고 자동 생성 모드가 아니면 스킵
    if not create_if_missing then
        local existing = obs.obs_get_source_by_name(WIDGET_SCENE)
        if existing == nil then
            return false
        end
        obs.obs_source_release(existing)
    end

    local game_src = obs.obs_get_source_by_name(cfg.game_source)
    if game_src == nil then
        if create_if_missing then
            obs.script_log(obs.LOG_WARNING, "[FPS HUD] 선택한 게임 소스를 찾을 수 없습니다: " .. cfg.game_source)
        end
        return false
    end

    local base_w, base_h = get_canvas_size()
    local pad_x, pad_y   = compute_padding(cfg.crop_w, cfg.crop_h)
    local total_w        = cfg.crop_w + 2 * pad_x
    local total_h        = cfg.crop_h + 2 * pad_y

    ------------------------------------------------------------------
    -- 1단계: [HUD 내부] 게임크롭 장면 구성
    ------------------------------------------------------------------
    local crop_scene_src, crop_scene = get_or_create_scene(INTERNAL_CROP_SCENE)
    if crop_scene_src == nil or crop_scene == nil then
        obs.obs_source_release(game_src)
        obs.script_log(obs.LOG_ERROR, "[FPS HUD] 내부 크롭 장면 생성에 실패했습니다.")
        return false
    end

    -- 기존에 다른 게임 소스가 들어있다면 제거
    local items = obs.obs_scene_enum_items(crop_scene)
    local game_item = nil
    if items ~= nil then
        for _, it in ipairs(items) do
            local it_src = obs.obs_sceneitem_get_source(it)
            local it_name = it_src and obs.obs_source_get_name(it_src) or ""
            if it_name == cfg.game_source and game_item == nil then
                game_item = it
            else
                obs.obs_sceneitem_remove(it)
            end
        end
        obs.sceneitem_list_release(items)
    end

    if game_item == nil then
        game_item = obs.obs_scene_add(crop_scene, game_src)
    end

    if game_item ~= nil then
        local p = obs.vec2()
        p.x, p.y = 0, 0
        obs.obs_sceneitem_set_pos(game_item, p)
        obs.obs_sceneitem_set_alignment(game_item, ALIGN_TOP_LEFT)
        local b = obs.vec2()
        b.x, b.y = base_w, base_h
        obs.obs_sceneitem_set_bounds_type(game_item, obs.OBS_BOUNDS_SCALE_INNER)
        obs.obs_sceneitem_set_bounds_alignment(game_item, ALIGN_CENTER)
        obs.obs_sceneitem_set_bounds(game_item, b)
        obs.obs_sceneitem_set_visible(game_item, true)
    end

    apply_crop_scene_filters(crop_scene_src)

    ------------------------------------------------------------------
    -- 2단계: [HUD 내부] 카드 프레임 이미지 소스 준비
    ------------------------------------------------------------------
    local frame_src = get_or_create_frame_source()

    ------------------------------------------------------------------
    -- 3단계: [HUD] 스킬·총알 위젯 장면 구성 (단일 위젯화)
    ------------------------------------------------------------------
    local widget_scene_src, widget_scene = get_or_create_scene(WIDGET_SCENE)
    if widget_scene_src == nil or widget_scene == nil then
        if frame_src then obs.obs_source_release(frame_src) end
        obs.obs_source_release(crop_scene_src)
        obs.obs_source_release(game_src)
        obs.script_log(obs.LOG_ERROR, "[FPS HUD] 위젯 장면 생성에 실패했습니다.")
        return false
    end

    -- 게임크롭 아이템 배치 (패딩만큼 안쪽)
    local crop_item = obs.obs_scene_find_source(widget_scene, INTERNAL_CROP_SCENE)
    if crop_item == nil then
        crop_item = obs.obs_scene_add(widget_scene, crop_scene_src)
    end
    if crop_item ~= nil then
        local p = obs.vec2()
        p.x, p.y = pad_x, pad_y
        local sc = obs.vec2()
        sc.x, sc.y = 1.0, 1.0
        obs.obs_sceneitem_set_alignment(crop_item, ALIGN_TOP_LEFT)
        obs.obs_sceneitem_set_bounds_type(crop_item, obs.OBS_BOUNDS_NONE)
        obs.obs_sceneitem_set_pos(crop_item, p)
        obs.obs_sceneitem_set_scale(crop_item, sc)
        obs.obs_sceneitem_set_visible(crop_item, true)
    end

    -- 카드 프레임 아이템 배치 (게임크롭 바로 위, 둥근 카드 스타일일 때만 표시)
    if frame_src ~= nil then
        local frame_item = obs.obs_scene_find_source(widget_scene, INTERNAL_FRAME_SOURCE)
        if frame_item == nil then
            frame_item = obs.obs_scene_add(widget_scene, frame_src)
        end
        if frame_item ~= nil then
            local p = obs.vec2()
            p.x, p.y = 0, 0
            local b = obs.vec2()
            b.x, b.y = total_w, total_h
            obs.obs_sceneitem_set_alignment(frame_item, ALIGN_TOP_LEFT)
            obs.obs_sceneitem_set_pos(frame_item, p)
            obs.obs_sceneitem_set_bounds_type(frame_item, obs.OBS_BOUNDS_STRETCH)
            obs.obs_sceneitem_set_bounds_alignment(frame_item, ALIGN_TOP_LEFT)
            obs.obs_sceneitem_set_bounds(frame_item, b)
            obs.obs_sceneitem_set_order(frame_item, obs.OBS_ORDER_MOVE_TOP)
            obs.obs_sceneitem_set_visible(frame_item, cfg.style == "card")
        end
    end

    -- 위젯 장면 자체를 (0, 0, total_w, total_h)로 정확히 자르기 -> 메인 장면에서 깔끔한 바운딩 박스!
    local widget_crop = get_or_create_filter(widget_scene_src, FILTER_WIDGET_CROP, "crop_filter", nil)
    if widget_crop ~= nil then
        local s = obs.obs_data_create()
        obs.obs_data_set_bool(s, "relative", false)
        obs.obs_data_set_int(s, "left", 0)
        obs.obs_data_set_int(s, "top", 0)
        obs.obs_data_set_int(s, "cx", total_w)
        obs.obs_data_set_int(s, "cy", total_h)
        obs.obs_source_update(widget_crop, s)
        obs.obs_source_set_enabled(widget_crop, true)
        obs.obs_data_release(s)
        obs.obs_source_release(widget_crop)
    end

    ------------------------------------------------------------------
    -- 4단계: 대상 방송 장면에 [HUD] 스킬·총알 위젯 배치
    ------------------------------------------------------------------
    local target_name = resolve_target_scene_name()
    if target_name ~= nil then
        local target_src = obs.obs_get_source_by_name(target_name)
        if target_src ~= nil then
            local target_scene = obs.obs_scene_from_source(target_src)
            if target_scene ~= nil then
                local widget_item = obs.obs_scene_find_source(target_scene, WIDGET_SCENE)
                local newly_added = false
                if widget_item == nil and create_if_missing then
                    widget_item = obs.obs_scene_add(target_scene, widget_scene_src)
                    newly_added = true
                end

                if widget_item ~= nil then
                    local pos_changed = (last_applied_pos.pos_x ~= cfg.pos_x)
                        or (last_applied_pos.pos_y ~= cfg.pos_y)
                        or (last_applied_pos.scale_pct ~= cfg.scale_pct)

                    if newly_added or force_transform or pos_changed then
                        local p = obs.vec2()
                        p.x = cfg.pos_x
                        p.y = cfg.pos_y
                        local sc = obs.vec2()
                        sc.x = cfg.scale_pct / 100.0
                        sc.y = cfg.scale_pct / 100.0

                        obs.obs_sceneitem_set_alignment(widget_item, ALIGN_TOP_LEFT)
                        obs.obs_sceneitem_set_bounds_type(widget_item, obs.OBS_BOUNDS_NONE)
                        obs.obs_sceneitem_set_pos(widget_item, p)
                        obs.obs_sceneitem_set_scale(widget_item, sc)
                        if newly_added then
                            obs.obs_sceneitem_set_visible(widget_item, true)
                        end

                        last_applied_pos.pos_x     = cfg.pos_x
                        last_applied_pos.pos_y     = cfg.pos_y
                        last_applied_pos.scale_pct = cfg.scale_pct
                    end
                end
            end
            obs.obs_source_release(target_src)
        end
    end

    if frame_src ~= nil then
        obs.obs_source_release(frame_src)
    end
    obs.obs_source_release(widget_scene_src)
    obs.obs_source_release(crop_scene_src)
    obs.obs_source_release(game_src)

    return true
end

--------------------------------------------------------------------------------
-- 프리셋 적용 / 토글 / 스타일 전환 / 위치 불러오기 기능
--------------------------------------------------------------------------------

local function apply_game_preset(preset_key, settings_obj, apply_theme)
    local p = PRESETS[preset_key]
    if p == nil then
        return false
    end

    -- 현재 OBS 캔버스 해상도(FHD/QHD/4K/HD)에 맞춰 자동 스케일링
    local base_w, base_h = get_canvas_size()
    local rx = base_w / 1920.0
    local ry = base_h / 1080.0

    local cx = math.floor(p.crop_x * rx + 0.5)
    local cy = math.floor(p.crop_y * ry + 0.5)
    local cw = math.floor(p.crop_w * rx + 0.5)
    local ch = math.floor(p.crop_h * ry + 0.5)
    local px = math.floor(p.pos_x  * rx + 0.5)
    local py = math.floor(p.pos_y  * ry + 0.5)

    cfg.game_preset = preset_key
    cfg.crop_x      = cx
    cfg.crop_y      = cy
    cfg.crop_w      = cw
    cfg.crop_h      = ch
    cfg.pos_x       = px
    cfg.pos_y       = py
    cfg.scale_pct   = p.scale_pct
    if apply_theme and p.frame_theme then
        cfg.frame_theme = p.frame_theme
    end

    local s = settings_obj or current_settings
    if s ~= nil then
        obs.obs_data_set_string(s, "game_preset", preset_key)
        obs.obs_data_set_int(s, "crop_x", cx)
        obs.obs_data_set_int(s, "crop_y", cy)
        obs.obs_data_set_int(s, "crop_w", cw)
        obs.obs_data_set_int(s, "crop_h", ch)
        obs.obs_data_set_int(s, "pos_x", px)
        obs.obs_data_set_int(s, "pos_y", py)
        obs.obs_data_set_int(s, "scale_pct", p.scale_pct)
        if apply_theme and p.frame_theme then
            obs.obs_data_set_string(s, "frame_theme", p.frame_theme)
        end
    end

    sync_hud_widget(false, true)
    obs.script_log(obs.LOG_INFO, "[FPS HUD] 게임 프리셋 적용됨: " .. p.label)
    return true
end

local function toggle_widget_visibility()
    local scenes = obs.obs_frontend_get_scenes()
    if scenes == nil then
        return
    end

    -- 먼저 현재 활성 장면의 위젯 상태를 기준으로 반전 결정
    local desired_visible = nil
    local cur_src = obs.obs_frontend_get_current_scene()
    if cur_src ~= nil then
        local cur_scene = obs.obs_scene_from_source(cur_src)
        if cur_scene ~= nil then
            local it = obs.obs_scene_find_source(cur_scene, WIDGET_SCENE)
            if it ~= nil then
                desired_visible = not obs.obs_sceneitem_visible(it)
            end
        end
        obs.obs_source_release(cur_src)
    end

    local toggled_count = 0
    for _, sc_src in ipairs(scenes) do
        local sc_name = obs.obs_source_get_name(sc_src)
        if not is_internal_name(sc_name) then
            local sc = obs.obs_scene_from_source(sc_src)
            if sc ~= nil then
                local it = obs.obs_scene_find_source(sc, WIDGET_SCENE)
                if it ~= nil then
                    if desired_visible == nil then
                        desired_visible = not obs.obs_sceneitem_visible(it)
                    end
                    obs.obs_sceneitem_set_visible(it, desired_visible)
                    toggled_count = toggled_count + 1
                end
            end
        end
    end

    obs.source_list_release(scenes)

    if toggled_count == 0 then
        obs.script_log(obs.LOG_INFO, "[FPS HUD] 아직 생성된 위젯이 없습니다. 스크립트 창에서 '위젯 자동 생성 / 적용'을 눌러주세요.")
    end
end

local function cycle_widget_style()
    local order = { "card", "feather_soft", "feather_strong" }
    local next_style = "card"
    for i, st in ipairs(order) do
        if cfg.style == st then
            next_style = order[(i % #order) + 1]
            break
        end
    end
    cfg.style = next_style
    if current_settings ~= nil then
        obs.obs_data_set_string(current_settings, "style", next_style)
    end
    sync_hud_widget(false, false)
    obs.script_log(obs.LOG_INFO, "[FPS HUD] 스타일 변경됨: " .. next_style)
end

local function cycle_game_preset()
    local next_key = PRESET_ORDER[1]
    for i, key in ipairs(PRESET_ORDER) do
        if cfg.game_preset == key then
            next_key = PRESET_ORDER[(i % #PRESET_ORDER) + 1]
            break
        end
    end
    apply_game_preset(next_key, current_settings, true)
end

local function import_current_transform()
    local target_name = resolve_target_scene_name()
    if target_name == nil then
        return false
    end
    local target_src = obs.obs_get_source_by_name(target_name)
    if target_src == nil then
        return false
    end

    local updated = false
    local target_scene = obs.obs_scene_from_source(target_src)
    if target_scene ~= nil then
        local it = obs.obs_scene_find_source(target_scene, WIDGET_SCENE)
        if it ~= nil then
            local p = obs.vec2()
            local sc = obs.vec2()
            obs.obs_sceneitem_get_pos(it, p)
            obs.obs_sceneitem_get_scale(it, sc)

            cfg.pos_x     = math.floor(p.x + 0.5)
            cfg.pos_y     = math.floor(p.y + 0.5)
            cfg.scale_pct = math.max(40, math.min(150, math.floor(sc.x * 100.0 + 0.5)))

            last_applied_pos.pos_x     = cfg.pos_x
            last_applied_pos.pos_y     = cfg.pos_y
            last_applied_pos.scale_pct = cfg.scale_pct

            if current_settings ~= nil then
                obs.obs_data_set_int(current_settings, "pos_x", cfg.pos_x)
                obs.obs_data_set_int(current_settings, "pos_y", cfg.pos_y)
                obs.obs_data_set_int(current_settings, "scale_pct", cfg.scale_pct)
            end
            updated = true
            obs.script_log(obs.LOG_INFO, string.format(
                "[FPS HUD] 현재 OBS 위치 불러옴: X=%d, Y=%d, 크기=%d%%",
                cfg.pos_x, cfg.pos_y, cfg.scale_pct
            ))
        end
    end

    obs.obs_source_release(target_src)
    return updated
end

--------------------------------------------------------------------------------
-- OBS 스크립트 UI 콜백
--------------------------------------------------------------------------------

local function on_preset_changed(props, prop, settings)
    local key = obs.obs_data_get_string(settings, "game_preset")
    if key ~= cfg.game_preset and PRESETS[key] ~= nil then
        apply_game_preset(key, settings, true)
        return true
    end
    return false
end

local function on_style_changed(props, prop, settings)
    local st = obs.obs_data_get_string(settings, "style")
    local theme_prop = obs.obs_properties_get(props, "frame_theme")
    if theme_prop ~= nil then
        obs.obs_property_set_visible(theme_prop, st == "card")
    end
    return true
end

local function on_create_button_clicked(props, prop)
    local ok = sync_hud_widget(true, true)
    if ok then
        obs.script_log(obs.LOG_INFO, "[FPS HUD] 스킬·총알 위젯 생성 및 적용 완료!")
    end
    return false
end

local function on_toggle_button_clicked(props, prop)
    toggle_widget_visibility()
    return false
end

local function on_import_pos_clicked(props, prop)
    return import_current_transform()
end

local function on_reset_coords_clicked(props, prop)
    local key = PRESETS[cfg.game_preset] and cfg.game_preset or "ow2"
    apply_game_preset(key, current_settings, false)
    return true
end

local function on_refresh_lists_clicked(props, prop)
    local p_game = obs.obs_properties_get(props, "game_source")
    if p_game ~= nil then
        populate_source_list(p_game)
    end
    local p_scene = obs.obs_properties_get(props, "target_scene")
    if p_scene ~= nil then
        populate_scene_list(p_scene)
    end
    obs.script_log(obs.LOG_INFO, "[FPS HUD] 소스 및 장면 목록을 새로고침했습니다.")
    return true
end

local function on_hotkey_toggle(pressed)
    if not pressed then return end
    toggle_widget_visibility()
end

local function on_hotkey_style(pressed)
    if not pressed then return end
    cycle_widget_style()
end

local function on_hotkey_preset(pressed)
    if not pressed then return end
    cycle_game_preset()
end

--------------------------------------------------------------------------------
-- OBS 스크립트 필수 라이프사이클 함수
--------------------------------------------------------------------------------

function script_description()
    return [[
<h2>FPS HUD</h2>
<p>우측 하단의 <b>스킬·무기·총알 영역</b>을 복제해 좌측 하단 <b>체력바 위</b>에 깔끔하게 띄워줍니다.<br/>
버츄얼 캐릭터를 우측 하단으로 내려도 시청자가 쿨타임과 잔탄을 편하게 볼 수 있습니다.</p>
<ul>
  <li><b>1단계:</b> <b>게임 프리셋</b>(오버워치2 / 에이펙스)과 <b>게임 캡처 소스</b>를 선택하세요.</li>
  <li><b>2단계:</b> <b>[위젯 자동 생성 / 적용]</b> 버튼을 누르면 체력바 위에 바로 생성됩니다.</li>
  <li><b>3단계:</b> 스타일(둥근 카드 ↔ 페더링)과 자르기/위치를 실시간으로 미세 조정하세요.</li>
  <li><b>단축키:</b> OBS <i>설정 → 단축키</i>에서 <b>[FPS HUD]</b>로 검색해 ON/OFF·스타일·게임 프리셋 전환 키를 지정할 수 있습니다.</li>
</ul>
<p style="color:#aaa;font-size:11px;">※ 오버워치 4스킬 영웅이라 왼쪽이 잘리면 '자르기 시작 X'를 1340, '너비'를 560으로 늘려주세요.</p>
]]
end

function script_defaults(settings)
    obs.obs_data_set_default_string(settings, "game_preset",  DEFAULTS.game_preset)
    obs.obs_data_set_default_string(settings, "game_source",  DEFAULTS.game_source)
    obs.obs_data_set_default_string(settings, "target_scene", DEFAULTS.target_scene)
    obs.obs_data_set_default_string(settings, "style",        DEFAULTS.style)
    obs.obs_data_set_default_string(settings, "frame_theme",  DEFAULTS.frame_theme)
    obs.obs_data_set_default_int(settings,    "hud_opacity",  DEFAULTS.hud_opacity)
    obs.obs_data_set_default_double(settings, "hud_contrast", DEFAULTS.hud_contrast)
    obs.obs_data_set_default_int(settings,    "crop_x",       DEFAULTS.crop_x)
    obs.obs_data_set_default_int(settings,    "crop_y",       DEFAULTS.crop_y)
    obs.obs_data_set_default_int(settings,    "crop_w",       DEFAULTS.crop_w)
    obs.obs_data_set_default_int(settings,    "crop_h",       DEFAULTS.crop_h)
    obs.obs_data_set_default_int(settings,    "pos_x",        DEFAULTS.pos_x)
    obs.obs_data_set_default_int(settings,    "pos_y",        DEFAULTS.pos_y)
    obs.obs_data_set_default_int(settings,    "scale_pct",    DEFAULTS.scale_pct)
end

function script_properties()
    local props = obs.obs_properties_create()

    -- 0. 게임 프리셋 (오버워치2 / 에이펙스 레전드)
    local p_preset = obs.obs_properties_add_list(
        props, "game_preset", "게임 프리셋 (1클릭 전환)",
        obs.OBS_COMBO_TYPE_LIST, obs.OBS_COMBO_FORMAT_STRING
    )
    for _, key in ipairs(PRESET_ORDER) do
        obs.obs_property_list_add_string(p_preset, PRESETS[key].label, key)
    end
    obs.obs_property_set_modified_callback(p_preset, on_preset_changed)

    -- 1. 소스 & 장면 선택
    local p_game = obs.obs_properties_add_list(
        props, "game_source", "게임 캡처 소스",
        obs.OBS_COMBO_TYPE_LIST, obs.OBS_COMBO_FORMAT_STRING
    )
    populate_source_list(p_game)

    local p_scene = obs.obs_properties_add_list(
        props, "target_scene", "표시할 방송 장면",
        obs.OBS_COMBO_TYPE_LIST, obs.OBS_COMBO_FORMAT_STRING
    )
    populate_scene_list(p_scene)

    obs.obs_properties_add_button(props, "btn_create", "위젯 자동 생성 / 적용", on_create_button_clicked)
    obs.obs_properties_add_button(props, "btn_toggle", "표시 / 숨기기 토글", on_toggle_button_clicked)
    obs.obs_properties_add_button(props, "btn_refresh", "소스·장면 목록 새로고침", on_refresh_lists_clicked)

    -- 2. 비주얼 스타일
    local p_style = obs.obs_properties_add_list(
        props, "style", "표시 스타일",
        obs.OBS_COMBO_TYPE_LIST, obs.OBS_COMBO_FORMAT_STRING
    )
    obs.obs_property_list_add_string(p_style, "1. 둥근 카드 / 프레임", "card")
    obs.obs_property_list_add_string(p_style, "2-1. 가장자리 페더링 (부드럽게)", "feather_soft")
    obs.obs_property_list_add_string(p_style, "2-2. 가장자리 페더링 (강하게)", "feather_strong")
    obs.obs_property_list_add_string(p_style, "3. 원본 사각형 (마스크 없음)", "none")
    obs.obs_property_set_modified_callback(p_style, on_style_changed)

    local p_theme = obs.obs_properties_add_list(
        props, "frame_theme", "카드 프레임 테마",
        obs.OBS_COMBO_TYPE_LIST, obs.OBS_COMBO_FORMAT_STRING
    )
    obs.obs_property_list_add_string(p_theme, "오버워치 오렌지 & 블루", "overwatch")
    obs.obs_property_list_add_string(p_theme, "에이펙스 레드 & 화이트", "apex")
    obs.obs_property_list_add_string(p_theme, "글래스 화이트 (공용)", "glass")
    obs.obs_property_list_add_string(p_theme, "미니멀 다크 (공용)", "minimal")
    obs.obs_property_set_visible(p_theme, cfg.style == "card")

    obs.obs_properties_add_int_slider(props, "hud_opacity", "HUD 투명도 (%)", 30, 100, 1)
    obs.obs_properties_add_float_slider(props, "hud_contrast", "HUD 대비 보정 (선명도)", -0.30, 0.50, 0.02)

    -- 3. 우측 하단 자르기 영역 (현재 캔버스 해상도 자동 대응)
    local base_w, base_h = get_canvas_size()
    local max_w = math.max(1920, base_w)
    local max_h = math.max(1080, base_h)
    obs.obs_properties_add_int_slider(props, "crop_x", "자르기 시작 X (왼쪽)", 0, max_w, 2)
    obs.obs_properties_add_int_slider(props, "crop_y", "자르기 시작 Y (위쪽)", 0, max_h, 2)
    obs.obs_properties_add_int_slider(props, "crop_w", "자르기 너비 (가로)", 100, math.floor(max_w * 0.55), 2)
    obs.obs_properties_add_int_slider(props, "crop_h", "자르기 높이 (세로)", 60, math.floor(max_h * 0.45), 2)

    -- 4. 체력바 위 배치 (위치 & 크기)
    obs.obs_properties_add_int_slider(props, "pos_x", "배치 위치 X (좌우)", -100, max_w, 2)
    obs.obs_properties_add_int_slider(props, "pos_y", "배치 위치 Y (상하)", -100, max_h, 2)
    obs.obs_properties_add_int_slider(props, "scale_pct", "위젯 크기 배율 (%)", 40, 150, 1)

    obs.obs_properties_add_button(props, "btn_import_pos", "OBS에서 직접 옮긴 위치 불러오기", on_import_pos_clicked)
    obs.obs_properties_add_button(props, "btn_reset", "현재 게임 프리셋 기본 좌표로 초기화", on_reset_coords_clicked)

    return props
end

function script_update(settings)
    current_settings = settings

    cfg.game_preset  = obs.obs_data_get_string(settings, "game_preset")
    cfg.game_source  = obs.obs_data_get_string(settings, "game_source")
    cfg.target_scene = obs.obs_data_get_string(settings, "target_scene")
    cfg.style        = obs.obs_data_get_string(settings, "style")
    cfg.frame_theme  = obs.obs_data_get_string(settings, "frame_theme")
    cfg.hud_opacity  = obs.obs_data_get_int(settings, "hud_opacity")
    cfg.hud_contrast = obs.obs_data_get_double(settings, "hud_contrast")
    cfg.crop_x       = obs.obs_data_get_int(settings, "crop_x")
    cfg.crop_y       = obs.obs_data_get_int(settings, "crop_y")
    cfg.crop_w       = obs.obs_data_get_int(settings, "crop_w")
    cfg.crop_h       = obs.obs_data_get_int(settings, "crop_h")
    cfg.pos_x        = obs.obs_data_get_int(settings, "pos_x")
    cfg.pos_y        = obs.obs_data_get_int(settings, "pos_y")
    cfg.scale_pct    = obs.obs_data_get_int(settings, "scale_pct")

    -- 이미 생성된 위젯이 있을 때만 실시간으로 설정 반영
    sync_hud_widget(false, false)
end

function script_load(settings)
    current_settings = settings

    -- 초기 위치 상태 기억 (OBS 재시작 직후 기존 드래그 위치를 덮어쓰지 않도록)
    last_applied_pos.pos_x     = obs.obs_data_get_int(settings, "pos_x")
    last_applied_pos.pos_y     = obs.obs_data_get_int(settings, "pos_y")
    last_applied_pos.scale_pct = obs.obs_data_get_int(settings, "scale_pct")

    -- 단축키 등록 1: 표시 ON/OFF
    hotkey_toggle_id = obs.obs_hotkey_register_frontend(
        "fps_hud_toggle",
        "[FPS HUD] 스킬·총알 표시 ON/OFF",
        on_hotkey_toggle
    )
    local arr_toggle = obs.obs_data_get_array(settings, "fps_hud_toggle")
    obs.obs_hotkey_load(hotkey_toggle_id, arr_toggle)
    obs.obs_data_array_release(arr_toggle)

    -- 단축키 등록 2: 스타일 순환 전환
    hotkey_style_id = obs.obs_hotkey_register_frontend(
        "fps_hud_cycle_style",
        "[FPS HUD] 스타일 전환 (둥근 카드 ↔ 페더링)",
        on_hotkey_style
    )
    local arr_style = obs.obs_data_get_array(settings, "fps_hud_cycle_style")
    obs.obs_hotkey_load(hotkey_style_id, arr_style)
    obs.obs_data_array_release(arr_style)

    -- 단축키 등록 3: 게임 프리셋 순환 전환 (오버워치2 ↔ 에이펙스)
    hotkey_preset_id = obs.obs_hotkey_register_frontend(
        "fps_hud_cycle_preset",
        "[FPS HUD] 게임 프리셋 전환 (오버워치2 ↔ 에이펙스)",
        on_hotkey_preset
    )
    local arr_preset = obs.obs_data_get_array(settings, "fps_hud_cycle_preset")
    obs.obs_hotkey_load(hotkey_preset_id, arr_preset)
    obs.obs_data_array_release(arr_preset)
end

function script_save(settings)
    local arr_toggle = obs.obs_hotkey_save(hotkey_toggle_id)
    obs.obs_data_set_array(settings, "fps_hud_toggle", arr_toggle)
    obs.obs_data_array_release(arr_toggle)

    local arr_style = obs.obs_hotkey_save(hotkey_style_id)
    obs.obs_data_set_array(settings, "fps_hud_cycle_style", arr_style)
    obs.obs_data_array_release(arr_style)

    local arr_preset = obs.obs_hotkey_save(hotkey_preset_id)
    obs.obs_data_set_array(settings, "fps_hud_cycle_preset", arr_preset)
    obs.obs_data_array_release(arr_preset)
end

function script_unload()
    current_settings = nil
end
