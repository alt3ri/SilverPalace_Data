local Visuals = require("Module/CommonSubModule/SubModule_QAGM/QAGMVisuals")
local Region = require("Module/CommonSubModule/SubModule_QAGM/Controller/QAGMParsedRegion")
local GameMapCapture = require("Module/CommonSubModule/SubModule_QAGM/Controller/QAGMGameMapCapture")
local Style = require("Module/CommonSubModule/SubModule_QAGM/QAGMStyle")
local ComboOptions = require("Module/CommonSubModule/SubModule_QAGM/QAGMComboOptions")
local Parameters = {}
local COORDINATE_EDITOR_HEIGHT = 324
local SCALAR_EDITOR_HEIGHT = 180

local function IsMobilePlatform()
  local cppUtil = _SP and _SP.CPPUtil
  if nil == cppUtil or type(cppUtil.IsMobilePlatform) ~= "function" then
    return false
  end
  local ok, mobile = pcall(cppUtil.IsMobilePlatform)
  return ok and true == mobile
end

local PARAMETER_DIALOG_SCALE = IsMobilePlatform() and 0.9 or 0.75
local ACTION_BUTTON_GAP = 36
local PRESET_SUMMARY_MAX_HEIGHT = 168

local function DisplayValue(value)
  if nil == value then
    return ""
  end
  return tostring(value)
end

local function Accepted(result)
  if nil == result or result.Accepted ~= true then
    error(result and result.Message or "Unavailable: QAGM macros disabled")
  end
  return result
end

local function Text(builder, path, parent, value, color, params)
  params = params or {}
  params.fontsize = params.fontsize or 30
  params.wraptext = params.wraptext ~= false
  params.fontcolor = params.fontcolor or color or Style.ParameterText
  params.padding_top = params.padding_top or 4
  params.padding_bottom = params.padding_bottom or 8
  Accepted(require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroFacade"):AddOrEditText({
    Builder = builder,
    Path = path,
    ParentPath = parent,
    Text = DisplayValue(value),
    Params = params
  }))
end

local function Box(builder, path, parent, kind, params, inputs)
  Accepted(require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroFacade"):AddOrEditBox({
    Builder = builder,
    Path = path,
    ParentPath = parent,
    BoxType = kind,
    Params = params,
    Inputs = inputs
  }))
end

local function Button(builder, owner, path, parent, label, callback, role, params)
  params = params or {}
  params.visualRole = role
  params.labelparams = params.labelparams or {
    fontsize = 30,
    fontcolor = "primary" == role and Style.OnAccentText or "quiet" == role and Style.ParameterMuted or Style.ActionText,
    padding_left = 24,
    padding_right = 24,
    padding_top = 14,
    padding_bottom = 14
  }
  Accepted(require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroFacade"):AddButton({
    Builder = builder,
    Path = path,
    ParentPath = parent,
    Text = label,
    Object = owner,
    Callback = callback,
    Params = params
  }))
end

local function EnumOptions(spec, value)
  local labels, values, failure = ComboOptions.Normalize(spec.Options or {})
  if nil == labels then
    error(failure)
  end
  local index = ComboOptions.FindIndex({elements = labels, optionvalues = values}, value)
  local selected = index and labels[index] or labels[1] or ""
  return labels, values, selected
end

local function PresetInfo(state, session)
  local presets = state:GetCommandPresets(session.Command) or {}
  local selected = state:GetSelectedCommandPreset(session.Command)
  local selectedId = type(selected) == "table" and selected.Id or selected
  local labels, ids, label, source, summary = {}, {}, "", "", ""
  local displayNames = {}
  for _, preset in ipairs(presets) do
    local text = DisplayValue(preset.DisplayName)
    if "" == text then
      text = preset.IsDefault and "\233\187\152\232\174\164\229\143\130\230\149\176" or "\229\143\130\230\149\176\233\162\132\232\174\190"
    end
    displayNames[text] = (displayNames[text] or 0) + 1
  end
  local usedLabels = {}
  for _, preset in ipairs(presets) do
    local text = DisplayValue(preset.DisplayName)
    if "" == text then
      text = preset.IsDefault and "\233\187\152\232\174\164\229\143\130\230\149\176" or "\229\143\130\230\149\176\233\162\132\232\174\190"
    end
    if displayNames[text] > 1 and preset.SourceFileName and "" ~= preset.SourceFileName then
      text = text .. " / " .. DisplayValue(preset.SourceFileName)
    end
    local base, occurrence = text, 1
    while usedLabels[text] do
      occurrence = occurrence + 1
      text = base .. " (" .. tostring(occurrence) .. ")"
    end
    usedLabels[text] = true
    labels[#labels + 1], ids[#ids + 1] = text, preset.Id
    if preset.Id == selectedId then
      label, source, summary = text, preset.SourceFileName or "", preset.Summary or ""
    end
  end
  if type(selected) == "table" then
    source, summary = selected.SourceFileName or source, selected.Summary or summary
  end
  if "" == label then
    label = labels[1] or ""
  end
  return labels, ids, label, "\230\157\165\230\186\144: " .. DisplayValue(source), DisplayValue(summary)
end

local function DialogSize(owner, session)
  local size = UE.USlateBlueprintLibrary.GetLocalSize(owner.WidgetBP.CanvasPanel_Root:GetCachedGeometry())
  local availableWidth = math.max(1, size.X - math.min(96, size.X * 0.08))
  local availableHeight = math.max(1, size.Y - math.min(96, size.Y * 0.08))
  local contentHeight = 620
  for _, spec in ipairs(session.Specs or {}) do
    contentHeight = contentHeight + (spec.Type == "Boolean" and 100 or spec.Name == "CoordinatesText" and COORDINATE_EDITOR_HEIGHT + 160 or 164)
    if DisplayValue((session.Errors or {})[spec.Name]) ~= "" then
      contentHeight = contentHeight + 44
    end
  end
  if session.IsMinimap then
    contentHeight = contentHeight + 230
  end
  return math.min(1200, availableWidth), math.min(contentHeight, availableHeight, 1300)
end

local function ResizeRegion(owner, region, session)
  local node = region.Entry and region.Entry.NodeByPath and region.Entry.NodeByPath.dialog
  local dialog = node and node.widget
  if nil == dialog then
    return false
  end
  local width, height = DialogSize(owner, session)
  if not region.DialogScaleApplied then
    dialog:SetRenderTransformPivot(UE.FVector2D(0.5, 0.5))
    dialog:SetRenderScale(UE.FVector2D(PARAMETER_DIALOG_SCALE, PARAMETER_DIALOG_SCALE))
    region.DialogScaleApplied = true
  end
  if region.DialogWidth ~= width then
    dialog:SetWidthOverride(width)
  end
  if region.DialogHeight ~= height then
    dialog:SetHeightOverride(height)
  end
  local summary = region.Entry.NodeByPath.summary
  local summarySize = region.Entry.NodeByPath["summary/size"]
  if summary and summary.widget then
    Visuals.SetTooltip(summary.widget, DisplayValue(summary.params.context))
  end
  if summarySize and summarySize.widget and UE.EWidgetClipping then
    summarySize.widget:SetClipping(UE.EWidgetClipping.ClipToBounds)
  end
  region.DialogWidth, region.DialogHeight = width, height
  return true
end

function Parameters.Resize(owner)
  local session = owner.ProductionState and owner.ProductionState:GetParameterSession()
  local region = owner.ParameterRegion
  if nil == session or nil == region or owner.ParameterSessionId ~= session.Id then
    return false
  end
  return ResizeRegion(owner, region, session)
end

local function Build(owner, region, session)
  local state, id = owner.ProductionState, session.Id
  local callbackOwner = {}
  local builder, failure = require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroFacade"):Begin({
    SchemaVersion = 1,
    OwnerId = owner.ExamplePreview.OwnerId .. "/parameters",
    GmKey = "editor",
    Registry = owner.Registry,
    RootType = "overlay",
    Context = {
      InternalProjection = true,
      ContentHost = region.Host
    }
  })
  if nil == builder then
    error(failure and failure.Message or "Unavailable: QAGM macros disabled")
  end
  
  local function Current(callback)
    return function(...)
      local current = state:GetParameterSession()
      if owner.ParameterRegion ~= region or owner.ExamplePreview == nil or nil == current or current.Id ~= id or current.ProfileId ~= session.ProfileId then
        return {
          Accepted = false,
          Code = "ExpiredSession",
          Message = "\229\143\130\230\149\176\228\188\154\232\175\157\229\183\178\229\164\177\230\149\136"
        }
      end
      return callback(...)
    end
  end
  
  local cancel = Current(function()
    return state:CancelParameters(id)
  end)
  Button(builder, callbackOwner, "dismiss", nil, "", cancel, nil, {
    alignment_h = "Fill",
    alignment_v = "Fill",
    buttoncolors = {
      normal = Style.ParameterBackdrop,
      hovered = Style.ParameterBackdrop,
      pressed = Style.ParameterBackdrop,
      disabled = Style.ParameterBackdrop
    }
  })
  local width, height = DialogSize(owner, session)
  Box(builder, "dialog", nil, "sizebox", {
    width = width,
    height = height,
    maxwidth = 1200,
    maxheight = 1300,
    alignment_h = "Center",
    alignment_v = "Center"
  })
  Box(builder, "surface", "dialog", "border", {
    backgroundcolor = Style.ParameterSurface,
    visualRole = "dialog",
    visibility = "visible",
    alignment_v = "Fill"
  })
  Box(builder, "body", "surface", "verticalbox", {
    padding_left = 32,
    padding_right = 32,
    padding_top = 28,
    padding_bottom = 28,
    alignment_v = "Fill"
  })
  Text(builder, "title", "body", session.Command.DisplayName or session.CommandKey, Style.ParameterText, {fontsize = 40, padding_bottom = 4})
  Text(builder, "subtitle", "body", session.IsMinimap and "\228\189\141\231\189\174\229\143\130\230\149\176" or "\229\143\130\230\149\176\232\174\190\231\189\174", Style.ParameterMuted, {fontsize = 28, padding_bottom = 12})
  if not session.IsMinimap then
    local labels, ids, selected, source, summary = PresetInfo(state, session)
    region.PresetIds = ids
    Box(builder, "metadata", "body", "border", {visualRole = "card", padding_bottom = 20})
    Box(builder, "metadata/body", "metadata", "verticalbox", {
      padding_left = 18,
      padding_right = 18,
      padding_top = 12,
      padding_bottom = 12
    })
    Text(builder, "preset/label", "metadata/body", "\229\143\130\230\149\176\233\162\132\232\174\190", Style.ParameterMuted, {fontsize = 28, padding_bottom = 8})
    Box(builder, "preset/size", "metadata/body", "sizebox", {height = 68, padding_bottom = 8})
    Accepted(require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroFacade"):AddOrEditComboBox({
      Builder = builder,
      Path = "preset",
      ParentPath = "preset/size",
      GM = false,
      Elements = labels,
      Value = selected,
      Object = callbackOwner,
      Callback = Current(function(_, _, index)
        local presetId = region.PresetIds[index]
        if nil == presetId then
          return {
            Accepted = false,
            Code = "InvalidPreset"
          }
        end
        return state:SelectCommandPreset(session.CommandKey, presetId)
      end),
      Params = {
        fontsize = 28,
        fontcolor = Style.ParameterText,
        enabled = #labels > 0,
        alignment_h = "Fill",
        alignment_v = "Fill",
        visualRole = "card"
      }
    }))
    Text(builder, "source", "metadata/body", source, Style.ParameterMuted, {fontsize = 28, padding_bottom = 4})
    Box(builder, "summary/size", "metadata/body", "sizebox", {maxheight = PRESET_SUMMARY_MAX_HEIGHT})
    Box(builder, "summary/scroll", "summary/size", "scrollbox", {
      orientation = "vertical",
      thickness = {10, 10},
      visibility = "visible"
    })
    Text(builder, "summary", "summary/scroll", summary, Style.ParameterMuted, {
      fontsize = 28,
      padding_top = 0,
      padding_bottom = 0
    })
  end
  Box(builder, "fields", "body", "scrollbox", {
    orientation = "vertical",
    slotsize = "Fill",
    alignment_v = "Fill",
    thickness = {10, 10},
    visibility = "visible"
  })
  if session.IsMinimap then
    Text(builder, "map/help", "fields", "\229\156\168\230\184\184\230\136\143\229\156\176\229\155\190\229\141\149\229\135\187\229\143\150\231\130\185\232\191\189\229\138\160\228\184\128\232\161\140XYZ\239\188\140\230\136\150\230\137\139\229\183\165\231\188\150\232\190\145\229\157\144\230\160\135\239\188\155\229\161\171\229\134\153\229\144\141\231\167\176\229\144\142\228\191\157\229\173\152\228\189\141\231\189\174\227\128\130", Style.ParameterMuted, {fontsize = 28})
    Text(builder, "map/height", "fields", "\230\156\170\229\143\150\229\136\176\233\171\152\229\186\166\230\151\182\228\189\191\231\148\168\233\187\152\232\174\164Z=" .. tostring(session.Command.FixedZ or "\230\156\170\233\133\141\231\189\174") .. "\239\188\140Z\229\143\175\231\187\167\231\187\173\231\188\150\232\190\145\227\128\130", Style.ParameterMuted, {fontsize = 28, padding_bottom = 14})
    Button(builder, callbackOwner, "map/capture", "fields", "\228\187\142\230\184\184\230\136\143\229\156\176\229\155\190\229\143\150\231\130\185", Current(function()
      return GameMapCapture.Start(owner, id)
    end), "secondary", {alignment_h = "Left", padding_bottom = 22})
  end
  region.Controls = {}
  for index, spec in ipairs(session.Specs or {}) do
    local name, path = spec.Name, "field/" .. tostring(index)
    local group, control = path .. "/group", path .. "/control"
    Box(builder, group, "fields", "verticalbox", {padding_bottom = 18, padding_right = 12})
    local value = "CoordinatesText" == name and session.CoordinatesText or session.Draft[name]
    local changed = Current(function(v)
      return state:SetParameterDraft(id, name, v)
    end)
    if spec.Type == "Boolean" then
      Box(builder, control, group, "sizebox", {height = 62})
      Accepted(require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroFacade"):AddCheckBox({
        Builder = builder,
        Path = path,
        ParentPath = control,
        Text = spec.DisplayName or name,
        Value = true == value,
        Object = callbackOwner,
        Callback = function(_, v)
          return changed(v)
        end,
        Params = {
          fontsize = 30,
          fontcolor = Style.ParameterText
        }
      }))
    else
      Text(builder, path .. "/label", group, spec.DisplayName or name, Style.ParameterText, {fontsize = 30, padding_bottom = 8})
      local coordinateList = "CoordinatesText" == name
      local searchable = true == spec.SearchBox or true == spec.searchBox
      local inputHeight = coordinateList and COORDINATE_EDITOR_HEIGHT or spec.Type == "Enum" and searchable and 132 or SCALAR_EDITOR_HEIGHT
      if coordinateList then
        Text(builder, path .. "/format", group, "\230\175\143\232\161\140\230\160\188\229\188\143\239\188\154X,Y,Z\239\188\140\228\190\139\229\166\130\239\188\1541,2,3\227\128\130\230\140\137Enter\230\141\162\232\161\140\239\188\155\229\157\144\230\160\135\232\190\131\229\164\154\230\151\182\229\143\175\229\156\168\232\190\147\229\133\165\230\161\134\229\134\133\228\184\138\228\184\139\230\187\154\229\138\168\227\128\130", Style.ParameterMuted, {
          fontsize = 26,
          padding_top = 0,
          padding_bottom = 10
        })
      end
      Box(builder, control, group, "sizebox", {height = inputHeight})
      if spec.Type == "Enum" then
        local options, values, selectedValue = EnumOptions(spec, value)
        Accepted(require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroFacade"):AddOrEditComboBox({
          Builder = builder,
          Path = path,
          ParentPath = control,
          GM = true == spec.GM or searchable,
          Options = spec.Options or options,
          Elements = options,
          Value = selectedValue,
          Object = callbackOwner,
          Callback = function(_, optionValue)
            return changed(optionValue)
          end,
          SearchBox = searchable,
          Params = {
            fontsize = 28,
            fontcolor = Style.ParameterText,
            alignment_v = "Fill",
            searchbox = searchable
          }
        }))
      else
        Box(builder, path .. "/row", control, "verticalbox", {alignment_v = "Fill"}, {
          {
            Path = path,
            Params = {
              value = nil == value and "" or tostring(value),
              fontsize = 30,
              fontcolor = Style.ParameterText,
              height = inputHeight,
              multiline = true,
              wraptext = not coordinateList,
              hinttext = coordinateList and [[
1,2,3
4,5,6
7,8,9]] or nil,
              alignment_v = "Fill",
              slotsize = "Fill",
              onvaluechanged = function(v)
                return changed(tostring(v))
              end
            }
          }
        })
      end
    end
    local message = DisplayValue((session.Errors or {})[name])
    Text(builder, path .. "/error", group, message, Style.Danger, {
      fontsize = 28,
      padding_top = 7,
      padding_bottom = 0,
      visibility = "" ~= message and "visible" or "collapsed"
    })
    region.Controls[name] = {Path = path, Spec = spec}
  end
  Box(builder, "actions", "body", "horizontalbox", {alignment_h = "Right", padding_top = 26})
  Button(builder, callbackOwner, "cancel", "actions", "\229\143\150\230\182\136", cancel, "quiet")
  if session.IsMinimap then
    Button(builder, callbackOwner, "new", "actions", "\230\150\176\229\187\186\228\189\141\231\189\174", Current(function()
      return state:BeginNewMinimapPosition(session.CommandKey)
    end), "secondary", {padding_left = 12})
    Button(builder, callbackOwner, "save", "actions", "\228\191\157\229\173\152\228\189\141\231\189\174", Current(function()
      return state:SavePositionSession(id)
    end), "primary", {padding_left = 12})
  else
    Button(builder, callbackOwner, "save", "actions", "\228\191\157\229\173\152\229\143\130\230\149\176", Current(function()
      return state:SaveParameterSession(id)
    end), "secondary", {padding_left = ACTION_BUTTON_GAP})
    Button(builder, callbackOwner, "confirm", "actions", "\231\161\174\232\174\164\230\137\167\232\161\140", Current(function()
      return state:ConfirmParameters(id)
    end), "primary", {padding_left = ACTION_BUTTON_GAP})
  end
  local mounted, reason = region:MountMacro(builder)
  if mounted then
    ResizeRegion(owner, region, session)
  end
  return mounted, reason
end

local function Refresh(region, state, session)
  local external = region.EditorRevision ~= session.EditorRevision
  for name, control in pairs(region.Controls) do
    local message = DisplayValue((session.Errors or {})[name])
    Accepted(region:Update(control.Path .. "/error", "TEXT", message))
    Accepted(region:Update(control.Path .. "/error", "VISIBLE", "" ~= message))
    if external then
      local value, kind = "CoordinatesText" == name and session.CoordinatesText or session.Draft[name], "VALUE"
      if control.Spec.Type == "Boolean" then
        kind, value = "CHECKED", true == value
      elseif control.Spec.Type == "Enum" then
        kind = "SETCOMBOBOXVALUE"
        local _, _, selected = EnumOptions(control.Spec, value)
        value = selected
      else
        value = nil == value and "" or tostring(value)
      end
      Accepted(region:Update(control.Path, kind, value))
    end
  end
  if external and not session.IsMinimap then
    local labels, ids, selected, source, summary = PresetInfo(state, session)
    region.PresetIds = ids
    Accepted(region:Update("preset", "OPTIONS", labels))
    Accepted(region:Update("preset", "SETCOMBOBOXVALUE", selected))
    Accepted(region:Update("source", "TEXT", source))
    Accepted(region:Update("summary", "TEXT", summary))
  end
  ResizeRegion(region.Owner, region, session)
  region.EditorRevision = session.EditorRevision
end

function Parameters.Sync(owner)
  local session = owner.ProductionState:GetParameterSession()
  local host, region = owner.WidgetBP.QAGMParameterHost, owner.ParameterRegion
  if owner.GameMapCapture and (nil == session or owner.GameMapCapture.SessionId ~= session.Id) then
    owner.GameMapCapture:Destroy(true)
  end
  if nil == session then
    if region then
      local called, ok, reason = pcall(region.Destroy, region)
      if not called then
        ok, reason = false, tostring(ok)
      end
      if not ok then
        region.CleanupPending = true
        host:SetVisibility(UE.ESlateVisibility.Collapsed)
        owner:ShowResult({
          Accepted = false,
          Code = "ParameterCleanup",
          Message = reason or "\229\143\130\230\149\176\233\157\162\230\157\191\230\184\133\231\144\134\229\164\177\232\180\165"
        })
        return false
      end
    end
    owner.ParameterRegion, owner.ParameterSessionId, owner.ParameterErrors = nil, nil, nil
    host:SetVisibility(UE.ESlateVisibility.Collapsed)
    return true
  end
  if region and owner.ParameterSessionId == session.Id then
    if region.CleanupPending then
      local called, cleaned, reason = pcall(region.Destroy, region)
      if not called then
        cleaned, reason = false, tostring(cleaned)
      end
      if not cleaned then
        region.CleanupPending = true
        host:SetVisibility(UE.ESlateVisibility.Collapsed)
        owner:ShowResult({
          Accepted = false,
          Code = "ParameterCleanup",
          Message = reason or "\229\143\130\230\149\176\233\157\162\230\157\191\230\184\133\231\144\134\229\164\177\232\180\165"
        })
        return false
      end
      owner.ParameterRegion, owner.ParameterSessionId = nil, nil
      region = nil
    else
      local ok, failure = pcall(Refresh, region, owner.ProductionState, session)
      if not ok then
        owner:ShowResult({
          Accepted = false,
          Code = "ParameterUpdate",
          Message = tostring(failure)
        })
      end
      return ok
    end
  end
  if region then
    local called, ok, reason = pcall(region.Destroy, region)
    if not called then
      ok, reason = false, tostring(ok)
    end
    if not ok then
      region.CleanupPending = true
      host:SetVisibility(UE.ESlateVisibility.Collapsed)
      owner:ShowResult({
        Accepted = false,
        Code = "ParameterCleanup",
        Message = reason or "\229\143\130\230\149\176\233\157\162\230\157\191\230\184\133\231\144\134\229\164\177\232\180\165"
      })
      return false
    end
    owner.ParameterRegion, owner.ParameterSessionId = nil, nil
  end
  region = Region.New(owner, host, "overlay")
  local called, mounted, reason = pcall(Build, owner, region, session)
  if not called or not mounted then
    local destroyCalled, destroyed = pcall(region.Destroy, region)
    destroyed = destroyCalled and false ~= destroyed
    if destroyed then
      owner.ParameterRegion = nil
    else
      region.CleanupPending = true
      owner.ParameterRegion = region
    end
    owner.ParameterSessionId = nil
    host:SetVisibility(UE.ESlateVisibility.Collapsed)
    owner:ShowResult({
      Accepted = false,
      Code = "ParameterLayout",
      Message = tostring(called and reason or mounted)
    })
    return false
  end
  owner.ParameterRegion = region
  owner.ParameterSessionId, region.EditorRevision = session.Id, session.EditorRevision
  host:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  return true
end

return Parameters
