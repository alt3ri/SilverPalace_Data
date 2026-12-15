local c_UMG_Intelligence_Center_Architecture_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Intelligence_Center_Architecture_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ArchitectureUISystem = self:GetSubModuleSystem("ArchitectureUISystem")
  self.ECloseBtnState = {Close = 0, Return = 1}
end

function c_UMG_Intelligence_Center_Architecture_Main:OnUnInitialize()
end

function c_UMG_Intelligence_Center_Architecture_Main:OnShow()
  self:RefreshBaseInfo()
  self.ViewModel:OpenWidget("UMG_Intelligence_Center_Architecture_List")
end

function c_UMG_Intelligence_Center_Architecture_Main:OnHidden()
end

function c_UMG_Intelligence_Center_Architecture_Main:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent(self.bExitFromKey)
  return true
end

function c_UMG_Intelligence_Center_Architecture_Main:RefreshBaseInfo()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", self.ParentSubModule.SubModuleConfig.TextID_SystemTitle)
  self.WidgetBP.UMG_Common_Top.WBP_Common_Btn_CloseGroup:WBPSetType_Static(self.ECloseBtnState.Return)
end

function c_UMG_Intelligence_Center_Architecture_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent(bExitFromKey)
  if self.ArchitectureUISystem then
    local _, CurrHouseItemIndex = self.ArchitectureUISystem:GetCurrHouseItemIndex()
    local Dispatch_Panel_LuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Intelligence_Center_Change_Dispatch_Panel")
    local bIsDispatchPanelVisible = Dispatch_Panel_LuaObject and Dispatch_Panel_LuaObject.bIsShow or false
    if bIsDispatchPanelVisible and CurrHouseItemIndex > 0 then
      self.ArchitectureUISystem:SetCurrHouseItemIndex(-1)
      self.ArchitectureUISystem.OnReturnBtnClicked:Broadcast()
      if bExitFromKey then
        _SP.AudioUtil.PlayAudioAt2DSync(14012)
      end
      return
    end
  end
  if self.ParentSubModule then
    self.ParentSubModule:TryExitSystem()
  end
end

return c_UMG_Intelligence_Center_Architecture_Main
