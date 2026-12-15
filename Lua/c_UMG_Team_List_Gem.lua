local c_UMG_Team_List_Gem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Team_List_Gem:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PCOrMobile = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self.TeamUISystem = self.ParentSubModule.SubSystems.GemUISystem
end

function c_UMG_Team_List_Gem:OnUnInitialize()
end

function c_UMG_Team_List_Gem:InitData(ParamsTab)
  self.CallBackLuaObject = ParamsTab.luaObject
  self.CallBackOnShow = ParamsTab.callBackOnShowFunc
  self.CallBackOnClose = ParamsTab.callBackOnCloseFunc
  self.CallBackOnShowParams = ParamsTab.callBackOnShowFuncParams
  self.CallBackOnCloseParams = ParamsTab.callBackOnCloseFuncParams
  self.IsShowTeamBtn = ParamsTab.iShowTeamBtn
end

function c_UMG_Team_List_Gem:OnShow()
  local WidgetName = "UMG_Team_ListPanel"
  local PanelLuaObject = self.ViewModel:GetWidgetLuaObject(WidgetName)
  self:SetWidgetLuaBindingValue("PCOrMobile", 0)
  _SP.UIUtil.AddChildToPanel(self.WidgetBP[WidgetName], self.WidgetBP, self.ControllerID, PanelLuaObject.WidgetBP, PanelLuaObject.ControllerID)
  self.ViewModel:OpenWidget(WidgetName)
  if self.CallBackOnShows then
    self.CallBackOnShow(self.CallBackLuaObject, self.CallBackOnShowParams)
  end
  self:AddOperation()
end

function c_UMG_Team_List_Gem:OnHidden()
  self:RemoveOperation()
end

function c_UMG_Team_List_Gem:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if false == bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_X then
    self:OnGamepadXKey()
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Y then
    self:OnGamepadYKey()
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
    self:OnGamepadViewKey()
    return true
  end
  return false
end

function c_UMG_Team_List_Gem:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_Team_List_Gem:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.OverlayAll:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  local OperationListGamepad = {
    {DescID = 1000012122}
  }
  Controller:SetOperationOnGamepad(OperationListGamepad)
end

function c_UMG_Team_List_Gem:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

function c_UMG_Team_List_Gem:OnExitKeyExecute()
  self:OnClose()
  return true
end

function c_UMG_Team_List_Gem:Btn_Close_1_OnButtonClicked()
  self:OnClose()
end

function c_UMG_Team_List_Gem:OnClose()
  local PanelLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Team_ListPanel")
  PanelLuaObject:OnClose()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Team_List_Gem:OnGamepadBKey()
  self:OnClose()
end

function c_UMG_Team_List_Gem:OnGamepadXKey()
  local PanelLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Team_ListPanel")
  if not PanelLuaObject then
    return
  end
  PanelLuaObject:Btn_FastFormation_OnButtonClicked()
end

function c_UMG_Team_List_Gem:OnGamepadYKey()
  local PanelLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Team_ListPanel")
  if not PanelLuaObject then
    return
  end
  PanelLuaObject:Btn_Enable_OnButtonClicked()
end

function c_UMG_Team_List_Gem:OnGamepadViewKey()
  local PanelLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Team_ListPanel")
  if not PanelLuaObject or self.TeamUISystem == nil then
    return
  end
  local PreviewTeamId = self.TeamUISystem.PreviewTeamID
  if not PreviewTeamId then
    return
  end
  PanelLuaObject:OnClickChangeName(PreviewTeamId)
end

return c_UMG_Team_List_Gem
