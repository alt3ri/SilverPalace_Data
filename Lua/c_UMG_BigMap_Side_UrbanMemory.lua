local c_UMG_BigMap_Side_UrbanMemory = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Base")

function c_UMG_BigMap_Side_UrbanMemory:OnInitialize_SubClass()
end

function c_UMG_BigMap_Side_UrbanMemory:OnUnInitialize_SubClass()
end

function c_UMG_BigMap_Side_UrbanMemory:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
end

function c_UMG_BigMap_Side_UrbanMemory:OnShow_SubClass()
  if not self.TagInfo then
    return
  end
  local NPCID = self.TagInfo.TagID
  local NPCCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable, NPCID)
  if not NPCCfg then
    _SP.Logger.LogCfgError("P_FunctionalNPCTable", NPCID, nil, "c_UMG_BigMap_Side_UrbanMemory:OnShow_SubClass Config error, NPCID: %d", NPCID)
    return
  end
  local ObserveID = NPCCfg.TemplateID
  self:SetRewardVisibility(UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Overlay_Tip_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetTitleText(self.TagInfo)
  self:SetTitleIcon(self.TagInfo)
  self.ObserveCollectionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ObserveCollectionTable)
  local ObserveCollection = self.ObserveCollectionTable[ObserveID]
  if ObserveCollection then
    self:SetPositionText(ObserveCollection.SubregionID)
  end
  local UrbanMemoryModule = _SP.ModuleManager.CurrentModule:GetSubModule("UrbanMemory")
  if not UrbanMemoryModule then
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_UrbanMemory:OnShow_SubClass:UrbanMemory is nil")
    return
  end
  local IconState = UrbanMemoryModule:GetObserveCollectionStateByID(NPCCfg.TemplateID)
  local IsUnLock = UrbanMemoryModule:GetUrbanMemoryTagIsLockState(IconState, NPCCfg.TemplateID)
  local C_ObserveboardTemplate = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ObserveboardTable)
  local UrbanMemoryInfo = C_ObserveboardTemplate[ObserveID]
  if not UrbanMemoryInfo then
    _SP.Logger.LogCfgError("C_ObserveboardTable", nil, nil, "c_UMG_BigMap_Side_UrbanMemory:UrbanMemoryInfo not found TagID: %d", ObserveID)
    return
  end
  if IsUnLock then
    self:SetWidgetLuaBindingLocalizedText("RichTxt_describe_Text", UrbanMemoryInfo.UnlockedMapTips)
  else
    self:SetWidgetLuaBindingLocalizedText("RichTxt_describe_Text", UrbanMemoryInfo.lockedMapTips)
  end
  local NavType = _SP.DataManager.DataEnumTypeConfig.NavType.UrbanMemory
  self.BigMapUtils:SetTrackButtonText(self, NavType, NPCID)
  self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Visible)
end

function c_UMG_BigMap_Side_UrbanMemory:DoTrackAfterTransmit()
  if not self.TagInfo then
    return
  end
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  local NavSys = NavModule and NavModule.SubSystems and NavModule.SubSystems.Navigation or nil
  if not NavSys then
    return
  end
  local NavPointInfo = NavSys:GetNavPointInfo(_SP.DataManager.DataEnumTypeConfig.NavType.UrbanMemory, self.TagInfo.TagID)
  if NavPointInfo then
    return
  end
  local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  if FunctionalNPCModule and FunctionalNPCModule.SetNPCNavigation then
    FunctionalNPCModule:SetNPCNavigation(self.TagInfo.TagID)
  end
end

function c_UMG_BigMap_Side_UrbanMemory:OnHidden_SubClass()
end

function c_UMG_BigMap_Side_UrbanMemory:BindEvent_Btn_Right_Button_OnClicked()
  if not self.TagInfo then
    return
  end
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  local NavSys = NavModule and NavModule.SubSystems and NavModule.SubSystems.Navigation or nil
  if not NavSys then
    return
  end
  local NavPointInfo = NavSys:GetNavPointInfo(_SP.DataManager.DataEnumTypeConfig.NavType.UrbanMemory, self.TagInfo.TagID)
  if NavPointInfo then
    NavSys:EndNavigation(_SP.DataManager.DataEnumTypeConfig.NavType.UrbanMemory)
    self:CloseSidePanel()
    return
  end
  local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  if FunctionalNPCModule and FunctionalNPCModule.SetNPCNavigation then
    FunctionalNPCModule:SetNPCNavigation(self.TagInfo.TagID)
  end
  self:CloseSidePanel()
end

function c_UMG_BigMap_Side_UrbanMemory:OnInput_Gamepad_Y()
  self:BindEvent_Btn_Right_Button_OnClicked()
end

function c_UMG_BigMap_Side_UrbanMemory:OnInput_Gamepad_LS()
end

function c_UMG_BigMap_Side_UrbanMemory:OnInputDeviceChanged_SubClass(DeviceType)
end

return c_UMG_BigMap_Side_UrbanMemory
