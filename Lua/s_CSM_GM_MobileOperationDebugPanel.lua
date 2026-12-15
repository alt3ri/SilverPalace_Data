local s_CSM_GM_MobileOperationDebugPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GM_MobileOperationDebugPanel:OnConstruct()
end

local DebugPanelName = "\231\167\187\229\138\168\231\171\175\231\129\181\230\149\143\229\186\166\232\176\131\230\149\180"

function s_CSM_GM_MobileOperationDebugPanel:OnInitialize()
  local CommonUIModule = self:GetOtherSubModule("CommonUISubModule")
  if CommonUIModule then
    self.TouchWidget_Lua = CommonUIModule:GetViewModel():GetWidgetLuaObject("UMG_TouchWidget")
  end
  self.PinchToZoomRateInput = {
    type = "input",
    hinttext = "PinchToZoomRate",
    width = 500
  }
  local PinchToZoomRate = self:GetPinchToZoomRate()
end

function s_CSM_GM_MobileOperationDebugPanel:OnUnInitialize()
end

function s_CSM_GM_MobileOperationDebugPanel:OnClear()
end

function s_CSM_GM_MobileOperationDebugPanel:GetPinchToZoomRate()
  if self.TouchWidget_Lua then
    return self.TouchWidget_Lua:Debug_GetPinchToZoomRate()
  end
  return 10
end

function s_CSM_GM_MobileOperationDebugPanel:SetPinchToZoomRate(Value)
  if self.TouchWidget_Lua then
    self.TouchWidget_Lua:Debug_SetPinchToZoomRate(tonumber(Value))
  end
  local PinchToZoomRate = self:GetPinchToZoomRate()
end

return s_CSM_GM_MobileOperationDebugPanel
