local c_UMG_BigMap_Side_CoreCollectionTrack = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Base")

function c_UMG_BigMap_Side_CoreCollectionTrack:OnInitialize_SubClass()
end

function c_UMG_BigMap_Side_CoreCollectionTrack:OnUnInitialize_SubClass()
end

function c_UMG_BigMap_Side_CoreCollectionTrack:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
end

function c_UMG_BigMap_Side_CoreCollectionTrack:OnShow_SubClass()
  if not self.TagInfo then
    return
  end
  local WorldCollectionInstanceID = self.TagInfo.TagID
  self:SetRewardVisibility(UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Overlay_Tip_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Left_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetTitleIcon(self.TagInfo)
  local WorldCollectionObjectConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WorldCollectObjTable)
  if WorldCollectionObjectConfig and WorldCollectionObjectConfig[WorldCollectionInstanceID] then
    local InstanceConfig = WorldCollectionObjectConfig[WorldCollectionInstanceID]
    if InstanceConfig.ClientBlockID then
      self:SetPositionText(InstanceConfig.ClientBlockID)
    end
  end
  local UrbanMemoryModule = _SP.ModuleManager.CurrentModule:GetSubModule("UrbanMemory")
  if not UrbanMemoryModule then
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_CoreCollectionTrack:OnShow_SubClass:UrbanMemory is nil")
    return
  end
  local CoreCollectionItemID = UrbanMemoryModule:GetCoreCollectionItemIDByInstanceID(WorldCollectionInstanceID)
  if 0 ~= CoreCollectionItemID then
    local ItemUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, CoreCollectionItemID)
    if ItemUIConfig then
      local CoreCollectionItemNameID = ItemUIConfig.Name
      if CoreCollectionItemNameID then
        local CoreCollectionItemNameStr = _SP.MultiLanguageManager:GetLanguageTransData(CoreCollectionItemNameID) or ""
        self:SetWidgetLuaBindingValue("TextBlock_Name_Text", CoreCollectionItemNameStr)
      else
        _SP.Logger.LogWarn("c_UMG_BigMap_Side_CoreCollectionTrack:CoreCollectionItemNameID not found TagID: %d", WorldCollectionInstanceID)
      end
      local CoreCollectionItemDescID = ItemUIConfig.Desc
      if CoreCollectionItemDescID then
        local CoreCollectionItemDescStr = _SP.MultiLanguageManager:GetLanguageTransData(CoreCollectionItemDescID) or ""
        self:SetWidgetLuaBindingValue("RichTxt_describe_Text", CoreCollectionItemDescStr)
      else
        _SP.Logger.LogWarn("c_UMG_BigMap_Side_CoreCollectionTrack:CoreCollectionItemDescID not found TagID: %d", WorldCollectionInstanceID)
      end
    end
  end
  local TrackedID = UrbanMemoryModule:GetTrackedCollectionInstanceID()
  if TrackedID == WorldCollectionInstanceID then
    self:SetWidgetLuaBindingLocalizedText("Btn_Right_Text_Info_Text", 1010500016)
  else
    self:SetWidgetLuaBindingLocalizedText("Btn_Right_Text_Info_Text", 1010500015)
  end
  self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Visible)
end

function c_UMG_BigMap_Side_CoreCollectionTrack:OnHidden_SubClass()
end

function c_UMG_BigMap_Side_CoreCollectionTrack:DoTrackAfterTransmit()
  if not self.TagInfo then
    return
  end
  self:SetCoreCollectionNavigation()
end

function c_UMG_BigMap_Side_CoreCollectionTrack:BindEvent_Btn_Right_Button_OnClicked()
  if not self.TagInfo then
    return
  end
  local UrbanMemoryModule = _SP.ModuleManager.CurrentModule:GetSubModule("UrbanMemory")
  if not UrbanMemoryModule then
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_CoreCollectionTrack:BindEvent_Btn_Right_Button_OnClicked UrbanMemory is nil")
    return
  end
  local WorldCollectionInstanceID = self.TagInfo.TagID
  local TrackedID = UrbanMemoryModule:GetTrackedCollectionInstanceID()
  if TrackedID == WorldCollectionInstanceID then
    UrbanMemoryModule:Send_CS_URBAN_MEMORY_SET_TRACK_REQ(0, false)
  else
    UrbanMemoryModule:Send_CS_URBAN_MEMORY_SET_TRACK_REQ(WorldCollectionInstanceID, false)
  end
  self:CloseSidePanel()
end

function c_UMG_BigMap_Side_CoreCollectionTrack:SetPositionText(SubRegionID)
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if WorldRegionModule then
    local RegionID = WorldRegionModule:GetRegionID(SubRegionID)
    local WorldID = WorldRegionModule:GetZoneID(SubRegionID)
    local Cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubRegionData, SubRegionID)
    local RegionCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RegionData, RegionID)
    local ZoneCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ZoneData, WorldID)
    if not (ZoneCfg and RegionCfg) or not Cfg then
      self:SetWidgetLuaBindingValue("Overlay_Position_Visibility", UE.ESlateVisibility.Collapsed)
    else
      self:SetWidgetLuaBindingValue("Overlay_Position_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      local PositionStr = table.concat({
        "<Address ",
        ZoneCfg.NameID,
        "|",
        RegionCfg.NameID,
        "|",
        Cfg.NameID,
        "></Address>"
      })
      PositionStr = _SP.RichTextUtil.TryRichTextConversation(PositionStr)
      self:SetWidgetLuaBindingValue("Txt_Position_Text", PositionStr)
    end
  end
end

function c_UMG_BigMap_Side_CoreCollectionTrack:SetCoreCollectionNavigation()
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  if not NavModule then
    _SP.Logger.LogWarn(string.format("c_UMG_BigMap_Side_CoreCollectionTrack:SetCoreCollectionNavigation, NavigationSubModule is nil"))
    return
  end
  local WorldRegionModule = _SP.ModuleManager.CurrentModule:GetSubModule("WorldRegionModule")
  if not WorldRegionModule then
    _SP.Logger.LogWarn(string.format("c_UMG_BigMap_Side_CoreCollectionTrack:SetCoreCollectionNavigation, WorldRegionModule is nil"))
    return
  end
  local WorldCollectionInstanceID = self.TagInfo.TagID
  if not WorldCollectionInstanceID then
    _SP.Logger.LogWarn(string.format("c_UMG_BigMap_Side_CoreCollectionTrack:SetCoreCollectionNavigation, WorldCollectionInstanceID is nil"))
    return
  end
  local CurrentWorld = WorldRegionModule:GetCurrentWorldID()
  local NavParam = NavModule:GetNavParam()
  NavParam.WorldID = CurrentWorld
  NavParam.LocationX = self.TagInfo.LocationX
  NavParam.LocationY = self.TagInfo.LocationY
  NavParam.LocationZ = self.TagInfo.LocationZ
  NavParam.IconID = self.TagInfo.IconID
  NavParam.IconPath = self.TagInfo.IconPath
  local TrackPair = NavModule:GetTrackTagPair()
  TrackPair.TrackType = _SP.DataManager.DataEnumTypeConfig.MapTrackType.MapTag
  TrackPair.MapID = CurrentWorld
  TrackPair.TagType = _SP.DataManager.DataEnumTypeConfig.MapTagType.CoreCollectionTrack
  TrackPair.TagID = WorldCollectionInstanceID
  NavModule:SetNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.CoreCollectionSearch, WorldCollectionInstanceID, NavParam, TrackPair)
end

function c_UMG_BigMap_Side_CoreCollectionTrack:RemoveCoreCollectionNavigation()
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  if not NavModule then
    _SP.Logger.LogWarn(string.format("c_UMG_BigMap_Side_CoreCollectionTrack:RemoveCoreCollectionNavigation, NavigationSubModule is nil"))
    return
  end
  local WorldCollectionInstanceID = self.TagInfo.TagID
  if not WorldCollectionInstanceID then
    _SP.Logger.LogWarn(string.format("c_UMG_BigMap_Side_CoreCollectionTrack:RemoveCoreCollectionNavigation, WorldCollectionInstanceID is nil"))
    return
  end
  NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.CoreCollectionSearch, WorldCollectionInstanceID)
end

function c_UMG_BigMap_Side_CoreCollectionTrack:OnInput_Gamepad_Y()
  self:BindEvent_Btn_Right_Button_OnClicked()
end

function c_UMG_BigMap_Side_CoreCollectionTrack:OnInput_Gamepad_LS()
end

function c_UMG_BigMap_Side_CoreCollectionTrack:OnInputDeviceChanged_SubClass(DeviceType)
end

return c_UMG_BigMap_Side_CoreCollectionTrack
