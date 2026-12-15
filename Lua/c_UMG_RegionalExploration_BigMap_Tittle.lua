local c_UMG_RegionalExploration_BigMap_Tittle = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RegionalExploration_BigMap_Tittle:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_RegionGamepadInput = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vis_RegionGamepadTip = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_RegionName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_RegionStaticProgress = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_RegionPercent = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vis_RegionTaskListList = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_RegionTaskList = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Float_RegionHigh = _SP.CommonDefine.WidgetLuaBindingType.float,
    Vis_RegionGamepadTip_Btn = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_RegionGamepadTip_BtnHover = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_RegionGamepadTip_LB = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_SituationTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SituationValue = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Collection_Tips_Vis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPRich_CollectionTips = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.MaxNum = 4.5
  self.FarMaxNum = 2
  self.ShowTask = {}
  self.PendingRewardHouseID = {}
  self.IconLoad = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:SetWidgetLuaBindingValue("Vis_RegionGamepadTip_Btn", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Vis_RegionGamepadTip_BtnHover", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("Text_RegionStaticProgress", 1820100015)
  self:SetWidgetLuaBindingLocalizedText("Text_SituationTitle", 1820100017)
  self:SetWidgetLuaBindingLocalizedText("Text_RegionGamepadInput", 1010700081)
  self.WorldRegion = self:GetOtherSubModule("WorldRegionModule")
  self.MapExplorationModule = self:GetOtherSubModule("MapExplorationManger")
  if self.ParentSubModule and self.ParentSubModule.SubSystems then
    self.BigMapSys = self.ParentSubModule.SubSystems.BigMap
  end
  self.UniFallViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Item_Btn.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.UniFallViewReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Item_Btn.BP_OnEntryReleased, self, self.OnListEntryReleased)
  self.BtnBind = {}
  self.TitleRedDotRegisterID = nil
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
end

function c_UMG_RegionalExploration_BigMap_Tittle:OnUnInitialize()
  self.WidgetBP.List_Item_Btn:ClearItems()
  if self.IconLoad then
    self.IconLoad:UnInitializeIconLoader()
    self.IconLoad = nil
  end
  for k, v in pairs(self.BtnBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnUnhovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnPressed)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnReleased)
  end
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewReleaseHandle)
  self:RemoveAllRedDot()
  self:UnRegisterRedPoint()
end

function c_UMG_RegionalExploration_BigMap_Tittle:OnShow()
  self.IsInWidget = false
  local SubRegionID = self.WorldRegion:GetCurrentMapID()
  SubRegionID = self.BigMapSys and self.BigMapSys:GetCurViewSubRegionID() or SubRegionID
  self:UpdateByViewSubRegion(SubRegionID)
  self:SetWidgetLuaBindingValue("Vis_RegionTaskListList", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Vis_RegionTaskList", UE.ESlateVisibility.Collapsed)
  self:OnInitNavigation()
  self:RegisterRedPoint()
  self:RegisterViewSubRegionChange()
end

function c_UMG_RegionalExploration_BigMap_Tittle:OnHidden()
  self:OnUnInitNavigation()
  self:UnRegisterViewSubRegionChange()
end

function c_UMG_RegionalExploration_BigMap_Tittle:UpdateByViewSubRegion(SubRegionID)
  if not SubRegionID then
    return
  end
  SubRegionID = self:_GetGroundSubRegionID(SubRegionID)
  self.SubRegionID = SubRegionID
  self.RegionID = self.WorldRegion:GetRegionID(SubRegionID)
  self:UpdateMapName()
  self:InitSubRegionProgress()
  self:InitUrbanMemoryTips()
  self:RefreshRedPoint()
end

function c_UMG_RegionalExploration_BigMap_Tittle:_GetGroundSubRegionID(MapID)
  local Cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SewerToGround, MapID)
  if Cfg and Cfg.GroundID and Cfg.GroundID > 0 then
    return Cfg.GroundID
  end
  return MapID
end

function c_UMG_RegionalExploration_BigMap_Tittle:RegisterViewSubRegionChange()
  if not self.BigMapSys then
    _SP.Logger.LogWarn("c_UMG_RegionalExploration_BigMap_Tittle:RegisterViewSubRegionChange BigMapSys is nil")
    return
  end
  self.BindID_ViewSubRegionChange = self.BigMapSys.Delegate_OnViewSubRegionChange:Register(self, self.OnViewSubRegionChange)
end

function c_UMG_RegionalExploration_BigMap_Tittle:UnRegisterViewSubRegionChange()
  if self.BindID_ViewSubRegionChange then
    self.BigMapSys.Delegate_OnViewSubRegionChange:UnRegister(self.BindID_ViewSubRegionChange)
    self.BindID_ViewSubRegionChange = nil
  end
end

function c_UMG_RegionalExploration_BigMap_Tittle:OnViewSubRegionChange(SubRegionID)
  if not SubRegionID then
    return
  end
  self:UpdateByViewSubRegion(SubRegionID)
end

function c_UMG_RegionalExploration_BigMap_Tittle:SetRegionalSituation()
  if self.MapExplorationModule:CheckSubRegionInvaid(self.SubRegionID) then
    local SituationLevelTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RegionalSecurityLevel)
    local SituationLevel = self.MapExplorationModule:GetSubregionSafeProgress(self.RegionID, self.SubRegionID)
    if SituationLevelTable[SituationLevel] then
      self:SetWidgetLuaBindingLocalizedText("Text_SituationTitle", 1820100017)
      self:SetWidgetLuaBindingLocalizedText("Text_SituationValue", SituationLevelTable[SituationLevel].Desc)
      if self.WidgetBP.Color_Situation[SituationLevel] then
        self.WidgetBP.SPTex_Safety:SetColorAndOpacity(self.WidgetBP.Color_Situation[SituationLevel])
      else
        _SP.Logger.LogFormat("c_UMG_RegionalExploration_BigMap_Tittle:SetRegionalSituation SituationLevel = %s can not find Color", SituationLevel)
      end
    else
      _SP.Logger.LogFormat("c_UMG_RegionalExploration_BigMap_Tittle:SetRegionalSituation SituationLevel = %s can not find Desc", SituationLevel)
      self:SetWidgetLuaBindingValue("Text_SituationTitle", "")
      self:SetWidgetLuaBindingValue("Text_SituationValue", "")
    end
  else
    _SP.Logger.Log("c_UMG_RegionalExploration_BigMap_Tittle:SetRegionalSituation CheckSubRegionInvaid false")
    self:SetWidgetLuaBindingValue("Text_SituationTitle", "")
    self:SetWidgetLuaBindingValue("Text_SituationValue", "")
  end
end

function c_UMG_RegionalExploration_BigMap_Tittle:UpdateMapName()
  local Cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubRegionData, self.SubRegionID)
  if Cfg then
    local NameID = Cfg.NameID
    self:SetWidgetLuaBindingLocalizedText("Text_RegionName", NameID)
  end
end

function c_UMG_RegionalExploration_BigMap_Tittle:InitSubRegionProgress()
  self.TraceProgress = 0
  local Progress, FinishNum, AllNum = self.MapExplorationModule:GetSubRegionTotalProgress(self.RegionID, self.SubRegionID)
  self.TraceProgress = Progress
  self:SetWidgetLuaBindingValue("Text_RegionPercent", string.format("%.2f%%", Progress))
  self:SetRegionalSituation()
end

function c_UMG_RegionalExploration_BigMap_Tittle:InitUrbanMemoryTips()
  self:SetWidgetLuaBindingValue("Collection_Tips_Vis", UE.ESlateVisibility.Collapsed)
  local UrbanMemoryModule = self:GetOtherSubModule("UrbanMemory")
  if not UrbanMemoryModule then
    _SP.Logger.LogWarn("c_UMG_RegionalExploration_BigMap_Tittle:InitUrbanMemoryTips: UrbanMemoryModule is nil")
    return
  end
  local UrbanMemoryID = UrbanMemoryModule:GetUrbanMemoryIDBySubRegionID(self.SubRegionID)
  if not UrbanMemoryID then
    _SP.Logger.LogWarn("c_UMG_RegionalExploration_BigMap_Tittle:InitUrbanMemoryTips: UrbanMemoryID is nil")
    return
  end
  local IsVisible = UrbanMemoryModule:GetObserveCollectionStateIsReachNotObserve(UrbanMemoryID)
  if IsVisible then
    self:SetWidgetLuaBindingValue("Collection_Tips_Vis", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local Cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubRegionData, self.SubRegionID)
  if Cfg then
    self:SetWidgetLuaBindingLocalizedText("SPRich_CollectionTips", 1011703001, _SP.LocalizeUtil.LocalizeMark(0), Cfg.NameID)
  end
end

function c_UMG_RegionalExploration_BigMap_Tittle:InitList()
  self.RegionID = self.WorldRegion:GetRegionID()
  self.SubRegionID = self.WorldRegion:GetCurrentMapID()
  self.UnFinishList = self.MapExplorationModule:GetSortedSequenceProgress(self.RegionID, self.SubRegionID)
  local Near2Finish = {}
  local Far2Finish = {}
  for Index, Info in ipairs(self.UnFinishList) do
    local Temp = {}
    Temp.RegionRegistType = Info.RegionRegistType
    Temp.TotalSequences = Info.TotalSequences
    Temp.CompletedSequences = Info.CompletedSequences
    Temp.ProgressPercent = Info.ProgressPercent
    if Info.ProgressPercent >= -1 then
      Near2Finish[#Near2Finish + 1] = Temp
    end
  end
  if #Near2Finish > 0 then
    self.ShowTask = Near2Finish
    table.sort(self.ShowTask, function(a, b)
      if a.ProgressPercent == b.ProgressPercent then
        return a.RegionRegistType < b.RegionRegistType
      else
        return a.ProgressPercent > b.ProgressPercent
      end
    end)
  else
    self.ShowTask = {}
  end
  if #self.ShowTask > 0 then
    self.WidgetBP.List_Item_Btn:BP_SetListItems(#self.ShowTask)
    self:SetWidgetLuaBindingValue("Vis_RegionTaskListList", UE.ESlateVisibility.Visible)
    self:SetWidgetLuaBindingValue("Vis_RegionTaskList", UE.ESlateVisibility.SelfHitTestInvisible)
    local High = math.min(89.25 * #self.ShowTask + 17.75, 89.25 * self.MaxNum + 12.5)
    self:SetWidgetLuaBindingValue("Float_RegionHigh", High)
  else
    self.WidgetBP.List_Item_Btn:BP_SetListItems(0)
    self:SetWidgetLuaBindingValue("Vis_RegionTaskListList", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Vis_RegionTaskList", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Float_RegionHigh", 0)
  end
end

function c_UMG_RegionalExploration_BigMap_Tittle:InitHouseButlerRewardRegister()
  local HomeButlerSubModule = self.ParentSubModule:GetOtherSubModule("HomesteadButler")
  if HomeButlerSubModule then
    HomeButlerSubModule:RegisterOnHouseButlerPendingDelegate(self, self.UpdateHouseButlerRewardList)
  end
end

function c_UMG_RegionalExploration_BigMap_Tittle:UpdateHouseButlerRewardList(HouseID)
  self.PendingRewardHouseID = {}
  local HomeButlerSubModule = self.ParentSubModule:GetOtherSubModule("HomesteadButler")
  if HomeButlerSubModule then
    local AllPendingDataList = HomeButlerSubModule:GetAllHouseIdPendingDataList()
    for HouseID, _ in pairs(AllPendingDataList) do
      self.PendingRewardHouseID[#self.PendingRewardHouseID + 1] = HouseID
    end
  end
  if #self.PendingRewardHouseID > 0 then
    self.WidgetBP.List_Item_Btn:BP_SetListItems(#self.PendingRewardHouseID)
    self:SetWidgetLuaBindingValue("Vis_RegionTaskListList", UE.ESlateVisibility.Visible)
    self:SetWidgetLuaBindingValue("Vis_RegionTaskList", UE.ESlateVisibility.SelfHitTestInvisible)
    local High = math.min(89.25 * #self.PendingRewardHouseID + 17.75, 89.25 * self.MaxNum + 12.5)
    self:SetWidgetLuaBindingValue("Float_RegionHigh", High)
  else
    self.WidgetBP.List_Item_Btn:BP_SetListItems(0)
    self:SetWidgetLuaBindingValue("Vis_RegionTaskListList", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Vis_RegionTaskList", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Float_RegionHigh", 0)
  end
end

function c_UMG_RegionalExploration_BigMap_Tittle:OnEntryInitialized(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local HouseID = self.PendingRewardHouseID[LuaIndex]
  if HouseID then
    local HomeButlerSubModule = self.ParentSubModule:GetOtherSubModule("HomesteadButler")
    if HomeButlerSubModule then
      local PendingDataList = HomeButlerSubModule:GetPendingDataListByHouseId(HouseID)
      local RewardCount = #PendingDataList
      local ProgressStr = string.format("+%d", RewardCount)
      Widget.Txt_ItemNum:SetText(ProgressStr)
    end
    Widget.TextBlock_AttributeName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1925100254))
    local FinalPath = self.ParentSubModule.SubModuleConfig.HouseInteriorButlerRewardIcon or ""
    self.IconLoad:LoadIcon(FinalPath, self, self.OnLoadIcon, Widget, "Img_Icon")
  end
  self.BtnBind[LuaIndex] = {}
  self.BtnBind[LuaIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnEntryClick, LuaIndex)
  self.BtnBind[LuaIndex].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnHovered, self, self.OnEntryHover, LuaIndex)
  self.BtnBind[LuaIndex].OnUnhovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnUnhovered, self, self.OnEntryUnhover, LuaIndex)
  self.BtnBind[LuaIndex].OnPressed = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnPressed, self, self.OnEntryPress, LuaIndex)
  self.BtnBind[LuaIndex].OnReleased = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnReleased, self, self.OnEntryReleased, LuaIndex)
end

function c_UMG_RegionalExploration_BigMap_Tittle:OnListEntryReleased(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  if self.BtnBind[TableIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnBind[TableIndex].OnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnBind[TableIndex].OnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnBind[TableIndex].OnUnhovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnBind[TableIndex].OnPressed)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnBind[TableIndex].OnReleased)
    self.BtnBind[TableIndex] = nil
  end
end

function c_UMG_RegionalExploration_BigMap_Tittle:OnLoadIcon(IconObject, ImgWidget, ImgWidgetIconName)
  if not IconObject then
    return
  end
  if ImgWidget[ImgWidgetIconName] then
    ImgWidget[ImgWidgetIconName]:SetBrushFromTexture(IconObject)
  end
end

function c_UMG_RegionalExploration_BigMap_Tittle:Btn_ClickArea_OnButtonClicked()
  local toastID = 0
  if self.MapExplorationModule:CheckSubRegionInvaid(self.SubRegionID) and self.MapExplorationModule:GetSubRegionTableDataByID(self.SubRegionID) then
    self.SwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("RegionalExplorationDetail", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {
      RegionID = self.RegionID,
      SubRegionID = self.SubRegionID
    }, false)
    self:ActiveFunctionalTrack_ClickUI()
  else
    self.SwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("RegionalExplorationTotal", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {}, false)
    if not self.SwitcherHandle then
      toastID = 1000012138
    end
  end
  if toastID > 0 then
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      PopupModule:ShowToastWidgetByID(toastID)
    end
  end
end

function c_UMG_RegionalExploration_BigMap_Tittle:Btn_ClickArea_OnButtonHovered()
  self:PlayAnimation("Hover")
end

function c_UMG_RegionalExploration_BigMap_Tittle:Btn_ClickArea_OnButtonUnhovered()
end

function c_UMG_RegionalExploration_BigMap_Tittle:OnEntryClick(DelegateID, Index)
  local Widget = self.WidgetBP.List_Item_Btn:GetEntryWidgetFromItem(Index - 1)
  if not Widget then
    return
  end
  local HouseID = self.PendingRewardHouseID[Index]
  if HouseID then
    local MapModule = self:GetOtherSubModule("MapSubModule")
    if not MapModule then
      return
    end
    local TagType = _SP.DataManager.DataEnumTypeConfig.MapTagType.InteriorHouse
    local WorldID = self.WorldRegion:GetCurrentWorldID()
    _SP.SystemFunctionController:SwitchMutexGroup("BigMapPanel", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "SystemJump", {
      IntArgs = {
        WorldID,
        TagType,
        HouseID
      }
    }, false)
  end
end

function c_UMG_RegionalExploration_BigMap_Tittle:OnEntryHover(DelegateID, Index)
  local Widget = self.WidgetBP.List_Item_Btn:GetEntryWidgetFromItem(Index - 1)
  if not Widget then
    return
  end
  self.OldHoverWidget = Widget
  Widget:PlayAnimation(Widget.Hover)
end

function c_UMG_RegionalExploration_BigMap_Tittle:OnEntryUnhover(DelegateID, Index)
  local Widget = self.WidgetBP.List_Item_Btn:GetEntryWidgetFromItem(Index - 1)
  if not Widget then
    return
  end
  Widget:PlayAnimationReverse(Widget.Hover)
end

function c_UMG_RegionalExploration_BigMap_Tittle:OnEntryPress(DelegateID, Index)
  local Widget = self.WidgetBP.List_Item_Btn:GetEntryWidgetFromItem(Index - 1)
  if not Widget then
    return
  end
end

function c_UMG_RegionalExploration_BigMap_Tittle:OnEntryReleased(DelegateID, Index)
  local Widget = self.WidgetBP.List_Item_Btn:GetEntryWidgetFromItem(Index - 1)
  if not Widget then
    return
  end
end

function c_UMG_RegionalExploration_BigMap_Tittle:OnInitNavigation()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_RegionalExploration_BigMap_Tittle:OnUnInitNavigation()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
end

function c_UMG_RegionalExploration_BigMap_Tittle:OnInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
    self:SetWidgetLuaBindingValue("Vis_RegionGamepadTip", UE.ESlateVisibility.SelfHitTestInvisible)
    if #self.ShowTask > 0 or #self.PendingRewardHouseID > 0 then
      self:SetWidgetLuaBindingValue("Vis_RegionGamepadTip_LB", UE.ESlateVisibility.SelfHitTestInvisible)
    end
  else
    self:SetWidgetLuaBindingValue("Vis_RegionGamepadTip", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Vis_RegionGamepadTip_LB", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_RegionalExploration_BigMap_Tittle:OutList()
  self.IsInWidget = false
  if self.OldHoverWidget then
    self.OldHoverWidget:PlayAnimation(self.OldHoverWidget.Focus, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  end
end

function c_UMG_RegionalExploration_BigMap_Tittle:ActiveFunctionalTrack_ClickUI()
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  local config = _SP.TrackSystem.Config
  event_data.sub_region_id = tostring(self.WorldRegion:GetCurrentMapID())
  event_data.progress = string.format("%.2f", self.TraceProgress or 0)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.RegionProcess, config.SubCategoryType.RegionProcess_Click, event_data)
end

function c_UMG_RegionalExploration_BigMap_Tittle:RegisterRedPoint()
  if not self.RedDotUIModule then
    return
  end
  local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  self.TitleRedDotRegisterID = self.RedDotUIModule:RegisterRedDotWidget(RedDotClientConfigType.MapExploration_Map, self.WidgetBP.UMG_Common_RedDot)
  self:RefreshRedPoint()
end

function c_UMG_RegionalExploration_BigMap_Tittle:RefreshRedPoint()
  if not self.RedDotUIModule then
    return
  end
  if not self.TitleRedDotRegisterID then
    return
  end
  self.ShowRedPoint = self.MapExplorationModule:IsSubRegionAllRewardClaimed(self.RegionID, self.SubRegionID)
  local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  if self.ShowRedPoint then
    self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.MapExploration_Map, nil, true, "RegionalExplorationBigMap")
  else
    self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.MapExploration_Map, nil, false, "RegionalExplorationBigMap")
  end
end

function c_UMG_RegionalExploration_BigMap_Tittle:UnRegisterRedPoint()
  if not self.RedDotUIModule then
    return
  end
  if self.TitleRedDotRegisterID then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.TitleRedDotRegisterID)
    self.TitleRedDotRegisterID = nil
  end
end

function c_UMG_RegionalExploration_BigMap_Tittle:RemoveAllRedDot()
  if not self.RedDotUIModule then
    return
  end
  self.RedDotUIModule:RemoveAllDynamicRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.MapExploration_Map)
end

return c_UMG_RegionalExploration_BigMap_Tittle
