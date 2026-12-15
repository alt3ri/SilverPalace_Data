local c_UMG_BigMap_Side_Duct = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Base")

function c_UMG_BigMap_Side_Duct:_IsHorizontalDuct()
  if not self.DuctModule or not self.DuctModule.GetDuctActorType then
    return false
  end
  return self.DuctModule:GetDuctActorType(self.TagInfo.TagID) == UE.ESPDuctActorType.Horizontal
end

function c_UMG_BigMap_Side_Duct:OnInitialize_SubClass()
  self.DuctModule = nil
  self.NavigationModule = nil
  self.NavType = nil
end

function c_UMG_BigMap_Side_Duct:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
end

function c_UMG_BigMap_Side_Duct:OnShow_SubClass()
  if not self.TagInfo then
    return
  end
  self.DuctModule = self:GetOtherSubModule("Duct")
  self.NavigationModule = self:GetOtherSubModule("NavigationSubModule")
  self.NavType = _SP.DataManager.DataEnumTypeConfig.NavType.Duct
  self:SetRewardVisibility(UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Overlay_Tip_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Visible)
  local bUnlocked = true
  if self.DuctModule and self.DuctModule.GetDuctLockState then
    local State = self.DuctModule:GetDuctLockState(self.TagInfo.TagID)
    if nil ~= State then
      bUnlocked = State ~= _SP.DataManager.DataEnumTypeConfig.DuctState.Locked
    end
  elseif nil ~= self.TagInfo.bUnlock then
    bUnlocked = self.TagInfo.bUnlock == true
  end
  if not bUnlocked then
    self:SetWidgetLuaBindingValue("Btn_Left_Visibility", UE.ESlateVisibility.Collapsed)
    if self:_IsHorizontalDuct() then
      self:SetWidgetLuaBindingValue("Overlay_Tip_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
  self:SetTitleText(self.TagInfo)
  self:SetTitleIcon(self.TagInfo)
  local DuctCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DuctInstanceObject, self.TagInfo.TagID)
  if DuctCfg and DuctCfg.SubRegionID then
    self:SetPositionText(DuctCfg.SubRegionID)
  end
  if self.DuctModule and self.DuctModule.GetDuctIconInfo then
    local Info = self.DuctModule:GetDuctIconInfo(self.TagInfo.TagID)
    if Info and Info.DescID then
      self:SetWidgetLuaBindingLocalizedText("RichTxt_describe_Text", Info.DescID)
    else
      self:SetWidgetLuaBindingValue("RichTxt_describe_Text", "")
    end
  else
    self:SetWidgetLuaBindingValue("RichTxt_describe_Text", "")
  end
  self.BigMapUtils:SetTrackButtonText(self, self.NavType, self.TagInfo.TagID)
  if bUnlocked then
    local TeleportID = self.DuctModule:GetRelativeTeleportPointID(self.TagInfo.TagID)
    if TeleportID then
      self:SetupTransmitButton_Default(TeleportID)
    end
  end
end

function c_UMG_BigMap_Side_Duct:DoTrackAfterTransmit()
  if not self.TagInfo then
    return
  end
  if self.NavigationModule and self.NavType and self.NavigationModule:IsInNavigation(self.NavType, self.TagInfo.TagID) then
    return
  end
  if self.DuctModule and self.DuctModule.SetDuctNavigation then
    self.DuctModule:SetDuctNavigation(self.TagInfo.TagID, false)
  end
end

function c_UMG_BigMap_Side_Duct:BindEvent_Btn_Right_Button_OnClicked()
  if not self.TagInfo then
    return
  end
  if self.NavigationModule and self.NavType and self.NavigationModule.IsInNavigation and self.NavigationModule:IsInNavigation(self.NavType, self.TagInfo.TagID) then
    if self.NavigationModule.EndNavigation then
      self.NavigationModule:EndNavigation(self.NavType)
    end
  elseif self.DuctModule and self.DuctModule.SetDuctNavigation then
    self.DuctModule:SetDuctNavigation(self.TagInfo.TagID, false)
  end
  self:CloseSidePanel()
end

return c_UMG_BigMap_Side_Duct
