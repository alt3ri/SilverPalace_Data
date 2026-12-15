local Roles = require("Module/CommonSubModule/SubModule_QAGM/QAGMControlRoles")
local c_UMG_QAGM_CompactList = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

local function Visibility(name)
  if UE ~= nil and nil ~= UE.ESlateVisibility and nil ~= UE.ESlateVisibility[name] then
    return UE.ESlateVisibility[name]
  end
  return name
end

function c_UMG_QAGM_CompactList:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_EmptyState_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_EmptyState_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_EmptyState_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EmptyState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_EmptyState_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EmptyState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VerticalBox_GMItems_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    VerticalBox_GMItems_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    VerticalBox_GMItems_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    VerticalBox_GMItems_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScrollBox_GMList_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScrollBox_GMList_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScrollBox_GMList_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScrollBox_GMList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.Items = {}
  self.ScrollOffset = 0
  self.LastValidMetrics = nil
  self.EmptyText = self.EmptyText or "No GM commands"
  Roles.ApplyText(self.WidgetBP and self.WidgetBP.Text_EmptyState, "description", "normal")
end

function c_UMG_QAGM_CompactList:SetItems(items)
  self.Items = type(items) == "table" and items or {}
  self.ScrollOffset = 0
  local empty = self.WidgetBP and self.WidgetBP.Text_EmptyState
  if nil ~= empty then
    if type(empty.SetText) == "function" then
      empty:SetText(self.EmptyText)
    end
    if "function" == type(empty.SetVisibility) then
      empty:SetVisibility(0 == #self.Items and Visibility("Visible") or Visibility("Collapsed"))
    end
  end
  self:SetScrollOffset(0)
  return #self.Items
end

function c_UMG_QAGM_CompactList:SetProjection(items)
  return self:SetItems(items)
end

function c_UMG_QAGM_CompactList:ReadLayoutMetrics()
  local scroll = self.WidgetBP and self.WidgetBP.ScrollBox_GMList
  local content = self.WidgetBP and self.WidgetBP.VerticalBox_GMItems
  
  local function ReadDesired(target)
    if nil == target or type(target.GetDesiredSize) ~= "function" then
      return nil
    end
    local ok, value = pcall(target.GetDesiredSize, target)
    if not ok or nil == value then
      return nil
    end
    return tonumber(value.Y or value.y or value.Height or value[2])
  end
  
  local contentHeight = ReadDesired(content)
  local viewportHeight
  if nil ~= scroll and type(scroll.GetCachedGeometry) == "function" then
    local ok, geometry = pcall(scroll.GetCachedGeometry, scroll)
    if ok and nil ~= geometry and "function" == type(geometry.GetLocalSize) then
      local sizeOk, size = pcall(geometry.GetLocalSize, geometry)
      if sizeOk and nil ~= size then
        viewportHeight = tonumber(size.Y or size.y or size.Height or size[2])
      end
    end
  end
  if nil == contentHeight or nil == viewportHeight then
    return self.LastValidMetrics or {
      ContentHeight = 0,
      ViewportHeight = 0,
      Maximum = 0,
      Valid = false
    }
  end
  self:SetScrollMetrics(contentHeight, viewportHeight)
  self.LastValidMetrics = {
    ContentHeight = self.ScrollContentHeight,
    ViewportHeight = self.ScrollViewportHeight,
    Maximum = self.ScrollMaximum or 0,
    Valid = true
  }
  return self.LastValidMetrics
end

function c_UMG_QAGM_CompactList:SetScrollMetrics(contentHeight, viewportHeight)
  self.ScrollContentHeight = math.max(0, tonumber(contentHeight) or 0)
  self.ScrollViewportHeight = math.max(0, tonumber(viewportHeight) or 0)
  self.ScrollMaximum = math.max(0, self.ScrollContentHeight - self.ScrollViewportHeight)
  self:SetScrollOffset(self.ScrollOffset or 0)
end

function c_UMG_QAGM_CompactList:SetScrollOffset(offset)
  self.ScrollOffset = math.max(0, math.min(tonumber(offset) or 0, self.ScrollMaximum or 0))
  local scroll = self.WidgetBP and self.WidgetBP.ScrollBox_GMList
  if nil ~= scroll and type(scroll.SetScrollOffset) == "function" then
    scroll:SetScrollOffset(self.ScrollOffset)
  end
  return self.ScrollOffset
end

function c_UMG_QAGM_CompactList:HandleWheel(wheel)
  local delta = tonumber(wheel) or 0
  if 0 == delta then
    return false
  end
  self:SetScrollOffset(self.ScrollOffset - delta)
  return true
end

function c_UMG_QAGM_CompactList:HandleTouchMove(deltaY)
  local delta = tonumber(deltaY) or 0
  if 0 == delta then
    return false
  end
  self:SetScrollOffset(self.ScrollOffset - delta)
  return true
end

function c_UMG_QAGM_CompactList:OnUnInitialize()
  self.Items = {}
  self.LastValidMetrics = nil
end

function c_UMG_QAGM_CompactList:OnShow()
end

function c_UMG_QAGM_CompactList:OnHidden()
end

return c_UMG_QAGM_CompactList
