local c_UMG_BigMap_Side_HorseRace = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Base")

function c_UMG_BigMap_Side_HorseRace:OnInitialize_SubClass()
  self.TagInfo = nil
end

function c_UMG_BigMap_Side_HorseRace:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
end

function c_UMG_BigMap_Side_HorseRace:OnShow_SubClass()
  if not self.TagInfo then
    return
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2, true)
  self:SetRewardVisibility(UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("List_Reward_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Txt_RewardTitle_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Visible)
  self:SetWidgetLuaBindingValue("Overlay_MidInfo_1_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Overlay_BottomInfo_1_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Overlay_Tip_Visibility", UE.ESlateVisibility.Collapsed)
  local NPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable)
  local NPCInfoTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_FunctionalNPCInfo)
  if NPCTable and NPCTable[self.TagInfo.TagID] then
    local MapID = NPCTable[self.TagInfo.TagID].MapID
    if MapID then
      self:SetPositionText(MapID)
    end
    if NPCInfoTable then
      local TemplateID = NPCTable[self.TagInfo.TagID].TemplateID
      local HorseRacingNPCTemplate = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HorseRacingNPCTemplate)
      if HorseRacingNPCTemplate and HorseRacingNPCTemplate[TemplateID] then
        local HorseRaceSubModule = self:GetOtherSubModule("HorseRace")
        local RacingTrackID = HorseRacingNPCTemplate[TemplateID].RacingTrackID
        local bTrackUnlocked = HorseRaceSubModule and HorseRaceSubModule.IsTrackUnlocked and HorseRaceSubModule:IsTrackUnlocked(RacingTrackID)
        local NPCInfoID = bTrackUnlocked and HorseRacingNPCTemplate[TemplateID].UnLockInfoID or HorseRacingNPCTemplate[TemplateID].LockInfoID
        local NPCInfo = NPCInfoTable[NPCInfoID]
        if NPCInfo then
          self:SetWidgetLuaBindingLocalizedText("TextBlock_Name_Text", NPCInfo.NameID)
          self:SetWidgetLuaBindingLocalizedText("RichTxt_describe_Text", NPCInfo.DescID)
        end
      end
    end
  end
  self:SetTitleIcon(self.TagInfo)
  self:RefreshTrackBtnText()
  local TransmitID = self:GetNPCTransmitID(self.TagInfo.TagID)
  if TransmitID then
    self:SetupTransmitButton_Default(TransmitID)
  end
  self.ParentSubModule:CloseRegionalExplorationBigMapTitle()
end

function c_UMG_BigMap_Side_HorseRace:DoTrackAfterTransmit()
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

function c_UMG_BigMap_Side_HorseRace:OnHidden_SubClass()
  self.ParentSubModule:OpenRegionalExplorationBigMapTitle()
end

function c_UMG_BigMap_Side_HorseRace:RefreshTrackBtnText()
  self.BigMapUtils:SetTrackButtonText(self, _SP.DataManager.DataEnumTypeConfig.NavType.NPC, self.TagInfo.TagID)
end

function c_UMG_BigMap_Side_HorseRace:BindEvent_Btn_Right_Button_OnClicked()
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

function c_UMG_BigMap_Side_HorseRace:OnInput_Gamepad_Y()
  self:BindEvent_Btn_Right_Button_OnClicked()
end

function c_UMG_BigMap_Side_HorseRace:OnInput_Gamepad_LS()
end

function c_UMG_BigMap_Side_HorseRace:OnInputDeviceChanged_SubClass(DeviceType)
end

return c_UMG_BigMap_Side_HorseRace
