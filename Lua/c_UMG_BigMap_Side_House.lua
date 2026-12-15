local c_UMG_BigMap_Side_House = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Base")

function c_UMG_BigMap_Side_House:OnInitialize_SubClass()
  self.HouseModule = nil
  self.NavigationModule = nil
  self.HouseRegionModule = nil
  self.NavType = nil
  self.HouseID = nil
  self.OnHouseButlerInfoRegisterID = nil
  self.C_HouseDataTable = nil
  self.bIsInteriorHouse = false
end

function c_UMG_BigMap_Side_House:OnUnInitialize_SubClass()
  self:UnregisterHouseButlerInfoDelegate()
end

function c_UMG_BigMap_Side_House:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
end

function c_UMG_BigMap_Side_House:OnShow_SubClass()
  if not self.TagInfo then
    return
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 3, true)
  self.HouseModule = self:GetOtherSubModule("House")
  self.NavigationModule = self:GetOtherSubModule("NavigationSubModule")
  self.HouseRegionModule = self:GetOtherSubModule("HouseRegion")
  self.HomesteadButlerModule = self:GetOtherSubModule("HomesteadButler")
  if not (self.HouseModule and self.NavigationModule) or not self.HouseRegionModule then
    return
  end
  self.NavType = _SP.DataManager.DataEnumTypeConfig.NavType.House
  self.HouseID = self.TagInfo.TagID
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_House:OnShow HouseID=%s HouseIDType=%s TagType=%s", tostring(self.HouseID), type(self.HouseID), tostring(self.TagInfo.TagType))
  self.C_HouseDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseTable)
  if not self.C_HouseDataTable then
    return
  end
  local IconPath = self.HouseModule:GetHouseIconPath(self.HouseID)
  if IconPath and self.MapViewMgr and self.MapViewMgr.IconLoader then
    self.MapViewMgr.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon_Base)
  end
  local SubModuleConfig = self.ParentSubModule.SubModuleConfig
  self:SetPositionText(self.HouseModule:GetHouseMapID(self.HouseID))
  self:SetRewardVisibility(UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("List_Reward_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Overlay_Tip_Visibility", UE.ESlateVisibility.Collapsed)
  local HouseInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseTable, self.HouseID) or {}
  local HouseDes = HouseInfo.HouseDes
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_House:RefreshDescription HouseID=%s RowFound=%s HouseDes=%s HouseDesType=%s", tostring(self.HouseID), tostring(next(HouseInfo) ~= nil), tostring(HouseDes), type(HouseDes))
  if HouseDes and type(HouseDes) == "number" then
    self:SetWidgetLuaBindingValue("RichTxt_describe_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("RichTxt_describe_Text", HouseDes)
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_House:DescriptionBound HouseID=%s LocalizeID=%s", tostring(self.HouseID), tostring(HouseDes))
  else
    self:SetWidgetLuaBindingValue("RichTxt_describe_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("RichTxt_describe_Text", "")
  end
  self:SetWidgetLuaBindingValue("Btn_Left_Visibility", UE.ESlateVisibility.Visible)
  self:SetWidgetLuaBindingLocalizedText("Btn_Right_Text_Info_Text", SubModuleConfig.LocID.GoHome)
  self:SetWidgetLuaBindingValue("Btn_Right_bDisable", true)
  self:SetWidgetLuaBindingValue("Overlay_MidInfo_2_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  local HouseData = self.HouseModule:GetHouseV2Data(self.HouseID) or {}
  local bHasOwnedHouse = self.HouseModule:IsOwnedHouse(self.HouseID)
  self.bIsInteriorHouse = HouseData.HouseType == _SP.DataManager.DataEnumTypeConfig.HouseType.Interior
  local BtnRightVis = bHasOwnedHouse and self.bIsInteriorHouse and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Overlay_BottomInfo_1_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Right_Visibility", BtnRightVis)
  self:RefreshHousePanel()
  if bHasOwnedHouse then
    self:ReqHouseButlerInfo()
  end
end

function c_UMG_BigMap_Side_House:OnHidden_SubClass()
end

function c_UMG_BigMap_Side_House:RefreshHousePanel()
  if not self.HouseID then
    return
  end
  local HouseName = ""
  if self.HouseModule then
    HouseName = self.HouseModule:GetHouseBusinessName(self.HouseID) or ""
  end
  self:SetWidgetLuaBindingValue("TextBlock_Name_Text", HouseName)
  if self.NavigationModule:IsInNavigation(self.NavType, self.HouseID) then
    self:SetWidgetLuaBindingLocalizedText("Btn_Left_Text_Info_Text", 1010500016)
  else
    self:SetWidgetLuaBindingLocalizedText("Btn_Left_Text_Info_Text", 1010500015)
  end
end

function c_UMG_BigMap_Side_House:BindEvent_Btn_Left_Button_OnClicked()
  if not (self.NavigationModule and self.HouseRegionModule and self.NavType) or not self.HouseID then
    return
  end
  local IsTracked = self.NavigationModule:IsInNavigation(self.NavType, self.HouseID)
  if IsTracked then
    self.HouseRegionModule:RemoveNavPoint(self.HouseID)
  else
    self.HouseRegionModule:SetNavPoint(self.HouseID)
  end
  local HouseModule = self:GetOtherSubModule("House")
  if HouseModule then
    local HouseData = HouseModule:GetHouseV2Data(self.HouseID)
    if HouseData then
      if IsTracked then
        HouseModule:TrackDataReport_House_UntrackClick(self.HouseID, HouseData.HouseType)
      else
        HouseModule:TrackDataReport_House_TrackClick(self.HouseID, HouseData.HouseType)
      end
    end
  end
  self:CloseSidePanel()
end

function c_UMG_BigMap_Side_House:ReqHouseButlerInfo()
  if not self.HouseID or not self.HouseModule then
    return
  end
  if not self.bIsInteriorHouse then
    return
  end
  local HouseButlerModule = self:GetOtherSubModule("HomesteadButler")
  if HouseButlerModule then
    self.OnHouseButlerInfoRegisterID = HouseButlerModule:RegisterOnHouseButlerInfoDelegate(self, self.OnHouseButlerInfoDelegate)
    HouseButlerModule:RequestHouseButlerInfo(self.HouseID)
  end
end

function c_UMG_BigMap_Side_House:UnregisterHouseButlerInfoDelegate()
  if not self.OnHouseButlerInfoRegisterID then
    return
  end
  local HouseButlerModule = self:GetOtherSubModule("HomesteadButler")
  if HouseButlerModule then
    HouseButlerModule:UnRegisterOnHouseButlerInfoDelegate(self.OnHouseButlerInfoRegisterID)
  end
end

function c_UMG_BigMap_Side_House:OnHouseButlerInfoDelegate(bSuccess, HouseId, ResultCode)
  if not bSuccess then
    return
  end
  if HouseId ~= self.HouseID then
    return
  end
  self:UnregisterHouseButlerInfoDelegate()
  self:UpdatRewardsTips()
  local HouseButlerModule = self:GetOtherSubModule("HomesteadButler")
  if HouseButlerModule then
    local TeleportSkillUnlocked = HouseButlerModule:IsTeleportToHouseButlerSkillUnlocked(self.HouseID)
    if TeleportSkillUnlocked then
      self:SetWidgetLuaBindingValue("Btn_Right_bDisable", false)
    end
  end
end

function c_UMG_BigMap_Side_House:UpdatRewardsTips()
  local bAvailableRewards = self:GetAvailableRewards()
  if not bAvailableRewards then
    return
  end
  local RewardsTipsWidget = self.ViewModel:GetWidgetLuaObject("UMG_BigMap_InteriorBulterTips")
  if not RewardsTipsWidget then
    return
  end
  RewardsTipsWidget:SetButlerRewardAvailableText()
end

function c_UMG_BigMap_Side_House:BindEvent_Btn_Right_Button_OnClicked()
  if not self.HouseID or not self.HouseModule then
    return
  end
  if self.bIsInteriorHouse then
    if self.HouseModule:TeleportToHouseInterior(self.HouseID) then
      self:CloseSidePanel()
    end
  else
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_House:BindEvent_Btn_Right_Button_OnClicked bIsInterior is false, HouseID is %s", self.HouseID)
  end
end

function c_UMG_BigMap_Side_House:GetAvailableRewards()
  if not self.HouseID or not self.HouseModule then
    return false
  end
  if not self.bIsInteriorHouse then
    return false
  end
  local butlerSubModule = self:GetOtherSubModule("HomesteadButler")
  if nil == butlerSubModule then
    return false
  end
  local butlerSystem = butlerSubModule:GetSubModuleSystem("HomesteadButler")
  if nil == butlerSystem then
    return false
  end
  return butlerSystem:HasPendingData(self.HouseID)
end

function c_UMG_BigMap_Side_House:JumpToSelectedHouse()
  if not self.HouseModule or not self.HouseID then
    self:CloseSidePanel()
    return
  end
  if not self.HouseModule:GetBlockInfoByHouseID(self.HouseID) then
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_House:Jump BlockInfo not found for HouseID=%s", self.HouseID)
    self:CloseSidePanel()
    return
  end
  self.HouseModule:OpenHouseDetailByID(self.HouseID)
  self:CloseSidePanel()
end

function c_UMG_BigMap_Side_House:OnInput_Gamepad_Y()
  self:BindEvent_Btn_Left_Button_OnClicked()
end

function c_UMG_BigMap_Side_House:OnInput_Gamepad_LS()
end

function c_UMG_BigMap_Side_House:OnInputDeviceChanged_SubClass(DeviceType)
end

return c_UMG_BigMap_Side_House
