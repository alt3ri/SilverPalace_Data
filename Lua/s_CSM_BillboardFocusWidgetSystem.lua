local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")
local s_CSM_BillboardFocusWidgetSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BillboardFocusWidgetSystem:OnConstruct(waitingList)
  self.Delegate_InfoViewStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.WidgetControllerMap = {}
  self.StateMapping = {}
end

function s_CSM_BillboardFocusWidgetSystem:OnInitialize(waitingList)
  local FunctionalNPCModule = self.ParentSubModule:GetOtherSubModule("FunctionalNPCModule")
  self.BillboardInfoSystem = FunctionalNPCModule and FunctionalNPCModule:GetSubModuleSystem("BillboardInfoSystem")
  self.NotifyBillboardSurveyStateChangedEventHandle = self.BillboardInfoSystem and self.BillboardInfoSystem:RegisterNotifyBillboardSurveyStateChangedEvent(self, self.OnBillboardSurveyStateChanged)
  local InfoViewMangerModule = self.ParentSubModule:GetOtherSubModule("InfoViewManager")
  self.InfoViewManger = InfoViewMangerModule and InfoViewMangerModule:GetSubModuleSystem("InfoViewManager")
  if self.InfoViewManger then
    self.InfoViewStateChangeHandle = self.InfoViewManger.Delegate_InfoViewStateChange:Register(self, self.OnInfoViewStateChange)
  end
end

function s_CSM_BillboardFocusWidgetSystem:OnUnInitialize()
  if self.BillboardInfoSystem and self.NotifyBillboardSurveyStateChangedEventHandle then
    self.BillboardInfoSystem:UnregisterNotifyBillboardSurveyStateChangedEvent(self.NotifyBillboardSurveyStateChangedEventHandle)
    self.NotifyBillboardSurveyStateChangedEventHandle = nil
  end
  if self.InfoViewStateChangeHandle then
    self.InfoViewManger.Delegate_InfoViewStateChange:UnRegister(self.InfoViewStateChangeHandle)
    self.InfoViewStateChangeHandle = nil
  end
  self.WidgetControllerMap = {}
end

function s_CSM_BillboardFocusWidgetSystem:RegisterWidgetController(SceneWidgetComponentID, Controller)
  if not SceneWidgetComponentID or not Controller then
    return
  end
  self.WidgetControllerMap[SceneWidgetComponentID] = Controller
end

function s_CSM_BillboardFocusWidgetSystem:UnRegisterWidgetController(SceneWidgetComponentID)
  if not SceneWidgetComponentID then
    return
  end
  self.WidgetControllerMap[SceneWidgetComponentID] = nil
  self.StateMapping[SceneWidgetComponentID] = nil
end

function s_CSM_BillboardFocusWidgetSystem:OnBillboardSurveyStateChanged(BillboardInstance, LastSurveyType, CurSurveyType)
end

function s_CSM_BillboardFocusWidgetSystem:GetTransInfoByWidgetCommpID(WidgetCompID)
end

function s_CSM_BillboardFocusWidgetSystem:GetState(InWidgetID)
  return self.StateMapping[InWidgetID]
end

function s_CSM_BillboardFocusWidgetSystem:OnInfoViewStateChange(WidgetCompID, CurState)
  self.StateMapping[WidgetCompID] = CurState
  self.Delegate_InfoViewStateChange:Broadcast(WidgetCompID, CurState)
end

return s_CSM_BillboardFocusWidgetSystem
