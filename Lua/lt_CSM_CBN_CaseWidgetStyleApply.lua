local CaseWidgetTable = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseWidgetTable")
local BoardByte = _SP.DataManager.DataEnumTypeConfig.BoardByteType
local M = {}

local function asNonEmptyString(raw)
  if nil == raw then
    return nil
  end
  if type(raw) == "string" then
    return "" ~= raw and raw or nil
  end
  return tostring(raw)
end

local function applyHexColorToWidget(widget, hexStr)
  if not widget or type(widget.SetColorAndOpacity) ~= "function" then
    _SP.Logger.LogWarn("[CBN_COLOR] applyHexColorToWidget \230\142\167\228\187\182\230\151\160 SetColorAndOpacity \232\183\179\232\191\135 hex=%s", tostring(hexStr))
    return
  end
  local lc = _SP.UIUtil.HexToFLinearColor(hexStr)
  if not lc then
    return
  end
  if "function" == type(widget.SetBrushTintColor) then
    widget:SetColorAndOpacity(lc)
    return
  end
  local slate = UE.FSlateColor()
  slate.SpecifiedColor = lc
  widget:SetColorAndOpacity(slate)
end

function M._OnMappingImageLoaded(owner, texture, widgetBP, imageName)
  if not texture or not widgetBP then
    return
  end
  local img = widgetBP[imageName]
  if not img then
    return
  end
  img:SetBrushFromTexture(texture, false)
end

function M._OnMappingMaterialTextureLoaded(owner, texture, widgetBP, imageName, materialParamName)
  if not (texture and widgetBP) or not materialParamName then
    return
  end
  local img = widgetBP[imageName]
  if not img or not img.GetDynamicMaterial then
    return
  end
  local material = img:GetDynamicMaterial()
  if material then
    material:SetTextureParameterValue(materialParamName, texture)
  end
end

function M.ApplyForBoardUmgType(ctx)
  local styleRow = ctx.styleRow
  local boardUmgType = ctx.boardUmgType
  local widgetBP = ctx.widgetBP
  local iconLoader = ctx.iconLoader
  local owner = ctx.owner
  if not (styleRow and widgetBP) or nil == boardUmgType or not owner then
    return 0
  end
  local tag = ctx.iconLoaderTag or "CaseWidgetStyle"
  local n = 0
  local rows = CaseWidgetTable.GetMappingRowsForBoardUmgType(boardUmgType)
  for i = 1, #rows do
    local mrow = rows[i]
    local fieldName = asNonEmptyString(mrow.CaseWidgetTableName)
    local comp = asNonEmptyString(mrow.CaseWidgetUMGComponentName)
    if fieldName and comp then
      local raw = CaseWidgetTable.GetStyleField(styleRow, fieldName)
      local byteType = mrow.BoardByteType
      local bt = type(byteType) == "string" and tonumber(byteType) or byteType
      if bt == BoardByte.ImagePath then
        local path = asNonEmptyString(raw)
        if path then
          if iconLoader then
            iconLoader:LoadIcon(path, owner, M._OnMappingImageLoaded, widgetBP, comp, tag)
            n = n + 1
          else
            _SP.Logger.LogWarn("[CBN_CaseWidgetStyle] ImagePath \233\156\128\232\166\129 iconLoader\239\188\140\229\173\151\230\174\181=%s", fieldName)
          end
        end
      elseif bt == BoardByte.Color then
        local hexStr = asNonEmptyString(raw)
        if hexStr then
          _SP.Logger.LogFormat("[CBN_COLOR] Color \229\173\151\230\174\181=%s \230\142\167\228\187\182=%s hex=%s raw=%s", tostring(fieldName), tostring(comp), hexStr, tostring(raw))
          local w = widgetBP[comp]
          applyHexColorToWidget(w, hexStr)
          n = n + 1
        end
      elseif bt == BoardByte.UMGPath then
        local path = asNonEmptyString(raw)
        local slot = widgetBP[comp]
        if path then
          if ctx.onUmgPath then
            ctx.onUmgPath(ctx.owner, mrow, slot, path, styleRow)
          else
            _SP.Logger.LogWarn("[CBN_CaseWidgetStyle] UMGPath \230\156\170\233\133\141\231\189\174 ctx.onUmgPath\239\188\140\232\183\179\232\191\135 Slot=%s Path=%s", comp, path)
          end
          n = n + 1
        end
      elseif bt == BoardByte.MaterialParameter then
        local path = asNonEmptyString(raw)
        local paramName = asNonEmptyString(mrow.Parameter1)
        if path and paramName then
          if iconLoader then
            iconLoader:LoadIcon(path, owner, M._OnMappingMaterialTextureLoaded, widgetBP, comp, paramName, tag)
            n = n + 1
          else
            _SP.Logger.LogWarn("[CBN_CaseWidgetStyle] MaterialParameter \233\156\128\232\166\129 iconLoader\239\188\140\229\173\151\230\174\181=%s", fieldName)
          end
        end
      end
    end
  end
  return n
end

return M
