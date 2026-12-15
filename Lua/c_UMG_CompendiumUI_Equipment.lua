local c_UMG_CompendiumUI_Equipment = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CompendiumUI_Equipment:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self.CommonTabList = self.WidgetBP.UMG_Common_Tab_Primary_PC.List_Tab
  self:InitListHandle()
end

function c_UMG_CompendiumUI_Equipment:OnUnInitialize()
  self:UnInitListHandle()
end

function c_UMG_CompendiumUI_Equipment:OnShow()
  self:UpdateUIByPlatform()
  self:UpdateCloseBtnByState()
  self:RefreshUI()
end

function c_UMG_CompendiumUI_Equipment:OnHidden()
end

function c_UMG_CompendiumUI_Equipment:InitListHandle()
  self.CommonTabListBindEvents = {}
  self.CommonTabListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.CommonTabList.BP_OnEntryInitialized, self, self.OnCommonTabListInitialized)
  self.CommonTabListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.CommonTabList.BP_OnEntryReleased, self, self.OnCommonTabListReleased)
end

function c_UMG_CompendiumUI_Equipment:UnInitListHandle()
  if self.CommonTabListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CommonTabListInitHandle)
    self.CommonTabListInitHandle = nil
  end
  if self.CommonTabListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CommonTabListReleaseHandle)
    self.CommonTabListReleaseHandle = nil
  end
end

function c_UMG_CompendiumUI_Equipment:OnCommonTabListInitialized(DelegateID, Index, Widget)
end

function c_UMG_CompendiumUI_Equipment:OnCommonTabListReleased(DelegateID, Index, Widget)
end

function c_UMG_CompendiumUI_Equipment:RefreshUI()
end

function c_UMG_CompendiumUI_Equipment:UpdateUIByPlatform()
  self.WidgetBP.UMG_Common_Tab_Primary_PC:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Tab_Moblie:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_CompendiumUI_Equipment:UpdateCloseBtnByState()
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex", 1)
end

function c_UMG_CompendiumUI_Equipment:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  local CompendiumMainUIModule = self:GetOtherSubModule("CompendiumUIMain")
  if CompendiumMainUIModule then
    CompendiumMainUIModule:SwitchCompendium(0, _SP.DataManager.DataEnumTypeConfig.CompendiumType.Equipment)
  end
end

return c_UMG_CompendiumUI_Equipment
