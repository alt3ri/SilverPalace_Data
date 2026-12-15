local c_UMG_BigMap_Side_Horde = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Base")

function c_UMG_BigMap_Side_Horde:OnInitialize_SubClass()
  self.NPCTable = nil
  self.NPCInfo = nil
end

function c_UMG_BigMap_Side_Horde:OnUnInitialize_SubClass()
end

function c_UMG_BigMap_Side_Horde:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
end

function c_UMG_BigMap_Side_Horde:OnShow_SubClass()
  self.NPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable)
  local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  local FuncNpcInfoSystem = FunctionalNPCModule and FunctionalNPCModule.SubSystems and FunctionalNPCModule.SubSystems.FuncNpcInfoSystem or nil
  if self.TagInfo and FuncNpcInfoSystem then
    self.NPCInfo = FuncNpcInfoSystem:GetFunctionalNPCIconInfoByNPCInstanceID(self.TagInfo.TagID)
    self:RefreshNpcPanel()
  end
end

function c_UMG_BigMap_Side_Horde:OnHidden_SubClass()
end

function c_UMG_BigMap_Side_Horde:RefreshNpcPanel()
  if not (self.TagInfo and self.NPCInfo and self.NPCTable) or not self.NPCTable[self.TagInfo.TagID] then
    return
  end
  self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Visible)
  self:SetRewardVisibility(UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Overlay_Tip_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("RichTxt_describe_Text", self.NPCInfo.DescID)
  local MapID = self.NPCTable[self.TagInfo.TagID].MapID
  self:SetTitleText(self.TagInfo)
  self:SetTitleIcon(self.TagInfo)
  self:SetPositionText(MapID)
  self.BigMapUtils:SetTrackButtonText(self, _SP.DataManager.DataEnumTypeConfig.NavType.NPC, self.TagInfo.TagID)
end

function c_UMG_BigMap_Side_Horde:DoTrackAfterTransmit()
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
    return
  end
  local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  if FunctionalNPCModule and FunctionalNPCModule.SetNPCNavigation then
    FunctionalNPCModule:SetNPCNavigation(self.TagInfo.TagID)
  end
end

function c_UMG_BigMap_Side_Horde:BindEvent_Btn_Right_Button_OnClicked()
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
  if FunctionalNPCModule and FunctionalNPCModule.SetNPCNavigation then
    FunctionalNPCModule:SetNPCNavigation(self.TagInfo.TagID)
  end
  self:CloseSidePanel()
end

function c_UMG_BigMap_Side_Horde:Btn_Track_OnButtonClicked()
  self:BindEvent_Btn_Right_Button_OnClicked()
end

function c_UMG_BigMap_Side_Horde:OnInput_Gamepad_Y()
  self:Btn_Track_OnButtonClicked()
end

function c_UMG_BigMap_Side_Horde:OnInput_Gamepad_LS()
end

function c_UMG_BigMap_Side_Horde:OnInputDeviceChanged_SubClass(DeviceType)
end

return c_UMG_BigMap_Side_Horde
