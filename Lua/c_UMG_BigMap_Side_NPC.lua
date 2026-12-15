local c_UMG_BigMap_Side_NPC = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Base")

function c_UMG_BigMap_Side_NPC:OnInitialize_SubClass()
  self.NPCTable = nil
  self.NPCInfo = nil
end

function c_UMG_BigMap_Side_NPC:OnUnInitialize_SubClass()
  self.NPCTable = nil
  self.NPCInfo = nil
end

function c_UMG_BigMap_Side_NPC:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
end

function c_UMG_BigMap_Side_NPC:OnShow_SubClass()
  if not self.TagInfo then
    return
  end
  self:SetRewardVisibility(UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Overlay_Tip_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Visible)
  self:SetTitleText(self.TagInfo)
  self:SetTitleIcon(self.TagInfo)
  self.NPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable)
  local MapID = self.NPCTable and self.NPCTable[self.TagInfo.TagID] and self.NPCTable[self.TagInfo.TagID].MapID or nil
  if MapID then
    self:SetPositionText(MapID)
  end
  local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  local FuncNpcInfoSystem = FunctionalNPCModule and FunctionalNPCModule.SubSystems and FunctionalNPCModule.SubSystems.FuncNpcInfoSystem or nil
  if FuncNpcInfoSystem and self.TagInfo then
    self.NPCInfo = FuncNpcInfoSystem:GetFunctionalNPCTrackIconInfoByNPCInstanceID(self.TagInfo.TagID)
    if self.NPCInfo then
      self:SetWidgetLuaBindingLocalizedText("RichTxt_describe_Text", self.NPCInfo.DescID)
    end
  end
  self.BigMapUtils:SetTrackButtonText(self, _SP.DataManager.DataEnumTypeConfig.NavType.NPC, self.TagInfo.TagID)
  local TransmitID = self:GetNPCTransmitID(self.TagInfo.TagID)
  if TransmitID then
    self:SetupTransmitButton_Default(TransmitID)
  end
end

function c_UMG_BigMap_Side_NPC:DoTrackAfterTransmit()
  if not self.TagInfo then
    return
  end
  local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  FunctionalNPCModule:SetNPCNavigation(self.TagInfo.TagID)
end

function c_UMG_BigMap_Side_NPC:OnHidden_SubClass()
  self.NPCInfo = nil
end

function c_UMG_BigMap_Side_NPC:BindEvent_Btn_Right_Button_OnClicked()
  if not self.TagInfo then
    return
  end
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  local NavSys = NavModule and NavModule.SubSystems and NavModule.SubSystems.Navigation or nil
  if not NavSys then
    return
  end
  local NavPointInfo = NavSys:GetNavPointInfo(_SP.DataManager.DataEnumTypeConfig.NavType.NPC, self.TagInfo.TagID)
  if NavPointInfo then
    NavSys:EndNavigation(_SP.DataManager.DataEnumTypeConfig.NavType.NPC)
    self:CloseSidePanel()
    return
  end
  local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  FunctionalNPCModule:SetNPCNavigation(self.TagInfo.TagID)
  self:CloseSidePanel()
end

function c_UMG_BigMap_Side_NPC:Btn_Track_OnButtonClicked()
  self:BindEvent_Btn_Right_Button_OnClicked()
end

function c_UMG_BigMap_Side_NPC:OnInput_Gamepad_Y()
  self:Btn_Track_OnButtonClicked()
end

function c_UMG_BigMap_Side_NPC:OnInput_Gamepad_LS()
end

function c_UMG_BigMap_Side_NPC:OnInputDeviceChanged_SubClass(DeviceType)
end

return c_UMG_BigMap_Side_NPC
