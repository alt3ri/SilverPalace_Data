local c_UMG_BigMap_Side_Teleport = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Base")

function c_UMG_BigMap_Side_Teleport:OnInitialize_SubClass()
end

function c_UMG_BigMap_Side_Teleport:OnUnInitialize_SubClass()
end

function c_UMG_BigMap_Side_Teleport:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
end

function c_UMG_BigMap_Side_Teleport:OnShow_SubClass()
  if not self.TagInfo then
    return
  end
  self:SetWidgetLuaBindingValue("Btn_Left_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Visible)
  self:SetRewardVisibility(UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("List_Reward_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Overlay_Tip_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetTitleText(self.TagInfo)
  self:SetTitleIcon(self.TagInfo)
  self.NPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable)
  if self.NPCTable and self.NPCTable[self.TagInfo.TagID] then
    local MapID = self.NPCTable[self.TagInfo.TagID].MapID
    if MapID then
      self:SetPositionText(MapID)
    end
  end
  local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  local FuncNpcInfoSystem = FunctionalNPCModule and FunctionalNPCModule.SubSystems and FunctionalNPCModule.SubSystems.FuncNpcInfoSystem or nil
  if FuncNpcInfoSystem and self.TagInfo then
    self.NPCInfo = FuncNpcInfoSystem:GetFunctionalNPCIconInfoByNPCInstanceID(self.TagInfo.TagID)
    if self.NPCInfo then
      self:SetWidgetLuaBindingLocalizedText("RichTxt_describe_Text", self.NPCInfo.DescID)
    end
  end
  self:RefreshTeleportBtnText()
end

function c_UMG_BigMap_Side_Teleport:OnHidden_SubClass()
  self.NPCInfo = nil
end

function c_UMG_BigMap_Side_Teleport:RefreshTeleportBtnText()
  if not self.TagInfo then
    return
  end
  local LocationPointModule = self:GetOtherSubModule("LocationPointModule")
  if not LocationPointModule then
    return
  end
  local BtnText
  local TeleportPointState = LocationPointModule:GetTeleportPointState(self.TagInfo.TagID)
  if TeleportPointState ~= _SP.DataManager.DataEnumTypeConfig.TeleportPointState.Unlocked then
    local NavModule = self:GetOtherSubModule("NavigationSubModule")
    local NavSys = NavModule and NavModule.SubSystems and NavModule.SubSystems.Navigation or nil
    if NavSys then
      local NavType = _SP.DataManager.DataEnumTypeConfig.NavType.Teleport
      local NavPointInfo = NavSys:GetNavPointInfo(NavType, self.TagInfo.TagID)
      BtnText = NavPointInfo and _SP.MultiLanguageManager:GetLanguageTransData(1010500016) or _SP.MultiLanguageManager:GetLanguageTransData(1010500015)
    else
      BtnText = _SP.MultiLanguageManager:GetLanguageTransData(1010500015)
    end
  else
    BtnText = _SP.MultiLanguageManager:GetLanguageTransData(1010500017)
  end
  BtnText = _SP.RichTextUtil.TryRichTextConversation(BtnText)
  self:SetWidgetLuaBindingValue("Btn_Right_Text_Info_Text", BtnText)
end

function c_UMG_BigMap_Side_Teleport:BindEvent_Btn_Right_Button_OnClicked()
  if not self.TagInfo then
    return
  end
  local LocationPointModule = self:GetOtherSubModule("LocationPointModule")
  if not LocationPointModule then
    _SP.Logger:LogError("LocationPointModule is nil")
    return
  end
  local TeleportId = self.TagInfo.TagID
  local TeleportPointState = LocationPointModule:GetTeleportPointState(TeleportId)
  if TeleportPointState ~= _SP.DataManager.DataEnumTypeConfig.TeleportPointState.Unlocked then
    local NavModule = self:GetOtherSubModule("NavigationSubModule")
    local NavSys = NavModule and NavModule.SubSystems and NavModule.SubSystems.Navigation or nil
    if not NavSys then
      return
    end
    local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
    local NavType = _SP.DataManager.DataEnumTypeConfig.NavType.Teleport
    local NavPointInfo = NavSys:GetNavPointInfo(NavType, TeleportId)
    if NavPointInfo then
      NavSys:EndNavigation(NavType)
    elseif FunctionalNPCModule and FunctionalNPCModule.SetNPCNavigation then
      FunctionalNPCModule:SetNPCNavigation(TeleportId)
    end
  else
    self:GetOtherSubModule("TransmitSystem"):TransmitByID(self.TagInfo.TagID)
  end
  self:CloseSidePanel()
end

function c_UMG_BigMap_Side_Teleport:Btn_Track_OnButtonClicked()
  self:BindEvent_Btn_Right_Button_OnClicked()
end

function c_UMG_BigMap_Side_Teleport:OnInput_Gamepad_Y()
  self:Btn_Track_OnButtonClicked()
end

function c_UMG_BigMap_Side_Teleport:OnInput_Gamepad_LS()
end

function c_UMG_BigMap_Side_Teleport:OnInputDeviceChanged_SubClass(DeviceType)
end

return c_UMG_BigMap_Side_Teleport
