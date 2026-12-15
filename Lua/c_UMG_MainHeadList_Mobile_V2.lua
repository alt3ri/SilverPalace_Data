local c_UMG_MainHeadList_Mobile_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MainHeadList_Mobile_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Overlay_Head01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Head02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Head03_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Head04_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.AttributeSystem = self.ParentSubModule:GetSubModuleSystem("AttributeSystem")
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if RoleManagerModule then
    self.CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
  end
  self.RoleWeaponSystem = self.ParentSubModule:GetSubModuleSystem("RoleWeapon")
  self.CharacterInfoSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.bIsWantedPoster = _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.ModuleType == _SP.CommonDefine.ModuleType.WantedPoster
  if self.bIsWantedPoster then
    self.WantedPosterGemSystemModule = self:GetOtherSubModule("WantedPosterGemSystem")
    self.WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  end
  self.MaxGemNumList = {}
  self.MaxGemNumListLoaded = false
  self.CanFight = false
  self.BannedList = {}
  self:InitGemSlotController()
  self:RefreshTeamList()
  if self.PlayerDetailModule then
    self.BindTeamRoleCreatedID = self.PlayerDetailModule:RegisterOnTeamRoleCreated(self, self.OnTeamRoleCreated)
    self.OnCharacterOverrideApplyHandle = self.PlayerDetailModule:RegisterCharacterOverrideApplyDelegate(self, self.OnCharacterOverrideApply)
    self.OnTmpTeamGemDataChangeHandle = self.PlayerDetailModule:RegisterOnTmpTeamGemDataChange(self, self.OnTmpTeamGemDataChange)
    self.TeamDataSystem = self.PlayerDetailModule:GetSubModuleSystem("TeamData")
    if self.TeamDataSystem then
      self.OnActiveTeamChangeHandle = self.TeamDataSystem:RegisterOnActiveTeamCharacterChange(self, self.OnActiveTeamChange)
    end
  end
  if self.CharacterOperatorSystem then
    self.OnRoleChangedHandle = self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:Register(self, self.OnRoleChanged)
  end
  if self.AttributeSystem then
    self.AttributeSystem.OnHpChange:Bind(self, self.OnHPChange)
    self.OnHPPercentChangedHandle = self.AttributeSystem.OnHPPercentChanged:Register(self, self.OnHPPercentChanged)
  end
  if self.RoleWeaponSystem then
    self.RoleWeaponSystem.OnWeaponUltimateCD:Bind(self, self.OnWeaponUltimateCD)
    self.BindWeaponAdmisChangeID = self.RoleWeaponSystem:RegisterWeaponAdmisChange(self, self.UpdateAdmissionState)
  end
  self.Bindid_EnterState = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
end

function c_UMG_MainHeadList_Mobile_V2:OnUnInitialize()
  if self.PlayerDetailModule then
    if self.BindTeamRoleCreatedID then
      self.PlayerDetailModule:UnRegisterOnTeamRoleCreated(self.BindTeamRoleCreatedID)
      self.BindTeamRoleCreatedID = nil
    end
    if self.OnCharacterOverrideApplyHandle then
      self.PlayerDetailModule:UnRegisterCharacterOverrideApplyDelegate(self.OnCharacterOverrideApplyHandle)
      self.OnCharacterOverrideApplyHandle = nil
    end
    if self.OnTmpTeamGemDataChangeHandle then
      self.PlayerDetailModule:UnRegisterOnTmpTeamGemDataChange(self.OnTmpTeamGemDataChangeHandle)
      self.OnTmpTeamGemDataChangeHandle = nil
    end
  end
  if self.TeamDataSystem and self.OnActiveTeamChangeHandle then
    self.TeamDataSystem:UnRegisterOnActiveTeamCharacterChange(self.OnActiveTeamChangeHandle)
    self.OnActiveTeamChangeHandle = nil
  end
  if self.CharacterOperatorSystem and self.OnRoleChangedHandle then
    self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:UnRegister(self.OnRoleChangedHandle)
    self.OnRoleChangedHandle = nil
  end
  if self.AttributeSystem then
    self.AttributeSystem.OnHpChange:UnBind()
    if self.OnHPPercentChangedHandle then
      self.AttributeSystem.OnHPPercentChanged:UnRegister(self.OnHPPercentChangedHandle)
      self.OnHPPercentChangedHandle = nil
    end
  end
  if self.RoleWeaponSystem then
    self.RoleWeaponSystem.OnWeaponUltimateCD:UnBind()
    if self.BindWeaponAdmisChangeID then
      self.RoleWeaponSystem:UnRegisterWeaponAdmisChange(self.BindWeaponAdmisChangeID)
      self.BindWeaponAdmisChangeID = nil
    end
  end
  if self.Bindid_EnterState then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.Bindid_EnterState)
    self.Bindid_EnterState = nil
  end
  self:UnInitGemSlotController()
end

function c_UMG_MainHeadList_Mobile_V2:OnShow()
  self:RefreshTeamList()
  self:UpdateAdmissionState()
  self:RefreshWantedPosterGemData()
end

function c_UMG_MainHeadList_Mobile_V2:OnHidden()
end

function c_UMG_MainHeadList_Mobile_V2:BuildHeadController()
  if not self.HeadControllerList or 0 == _SP.CountOfTableValue(self.HeadControllerList) then
    self.HeadControllerList = {}
    for SlotIndex = 1, 4 do
      local HeadItem = self.WidgetBP["HeadListItem0" .. SlotIndex]
      if HeadItem then
        local HeadController = self.ViewModel:GetWidgetLuaObjectByUserWidget(HeadItem)
        if HeadController then
          HeadController:InitSlotData(SlotIndex)
          self.HeadControllerList[SlotIndex] = HeadController
        else
          _SP.Logger.LogWarn("c_UMG_MainHeadList_Mobile_V2:BuildHeadController HeadController is nil, SlotIndex: %s", SlotIndex)
        end
      end
    end
  end
end

function c_UMG_MainHeadList_Mobile_V2:OnEnterWorldState(fromState, toState)
  self:ShowByWorldState(fromState.EWS, toState.EWS)
end

function c_UMG_MainHeadList_Mobile_V2:ShowByWorldState(FromWorldState, WorldState)
  local showAdmission = {
    [UE.EWorldState.EWS_Fight] = 1,
    [UE.EWorldState.EWS_PostFight] = 1
  }
  local CanFight = 1 == showAdmission[WorldState]
  if self.CanFight ~= CanFight then
    self.CanFight = CanFight
    for SlotIndex = 1, 4 do
      local HeadController = self.HeadControllerList[SlotIndex]
      if not HeadController then
        _SP.Logger.LogWarn("c_UMG_MainHeadList_Mobile_V2:ShowByWorldState HeadController is nil, SlotIndex: %s", SlotIndex)
      else
        HeadController:UpdateBigSkillVisibility(CanFight)
        HeadController:UpdateImageChangeShow(CanFight)
      end
    end
  end
  self:RefreshWantedPosterGemData()
end

function c_UMG_MainHeadList_Mobile_V2:OnTeamRoleCreated()
  self:RefreshTeamList()
end

function c_UMG_MainHeadList_Mobile_V2:OnActiveTeamChange()
  self:RefreshTeamList()
end

function c_UMG_MainHeadList_Mobile_V2:OnCharacterOverrideApply()
  self:RefreshTeamList()
end

function c_UMG_MainHeadList_Mobile_V2:ShowHeadListByBannedList(BannedList)
  self.BannedList = BannedList or {}
  self:RefreshTeamList()
end

function c_UMG_MainHeadList_Mobile_V2:RefreshTeamList()
  self:BuildHeadController()
  self.SlotIndexInfoMap = {}
  self.RoleIndexInfoMap = {}
  self.CurSelectRealIndex = self.CharacterOperatorSystem and self.CharacterOperatorSystem:GetCurRoleIndex()
  local CurrentTeamList = {}
  if self.bIsWantedPoster then
    local WantedPosterID = self.WantedPosterGameplayModule and self.WantedPosterGameplayModule:GetWantedPosterID() or 0
    CurrentTeamList = self.PlayerDetailModule and self.PlayerDetailModule:GetCurrentCharacterTeamIDsConst_Temp(_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED, WantedPosterID) or {}
  else
    CurrentTeamList = self.PlayerDetailModule and self.PlayerDetailModule:GetCurrentTeamList() or {}
  end
  if 0 == _SP.CountOfTableValue(CurrentTeamList) then
    _SP.Logger.LogError("c_UMG_MainHeadList_Mobile_V2:RefreshTeamList CurrentTeamList is nil")
    return
  end
  local RealIndex = 0
  for SlotIndex = 1, 4 do
    local RoleID = CurrentTeamList[SlotIndex]
    local HeadController = self.HeadControllerList[SlotIndex]
    local IsBanned = self.BannedList[SlotIndex]
    if not HeadController then
      _SP.Logger.LogWarn("c_UMG_MainHeadList_Mobile_V2:RefreshTeamList HeadController is nil, SlotIndex: %s", SlotIndex)
    elseif RoleID and 0 ~= RoleID then
      RealIndex = RealIndex + 1
      self.SlotIndexInfoMap[SlotIndex] = {RoleID = RoleID, RealIndex = RealIndex}
      self.RoleIndexInfoMap[RealIndex] = {RoleID = RoleID, SlotIndex = SlotIndex}
      HeadController:ResetRoleID(RoleID, RealIndex, IsBanned)
    else
      self.SlotIndexInfoMap[SlotIndex] = {RoleID = 0, RealIndex = -1}
    end
  end
  self:RefreshSelect()
  self:CheckHPIncreaseEvent()
end

function c_UMG_MainHeadList_Mobile_V2:OnHPChange(RoleIndex, HP, MAXHP, LastHP)
  local RoleInfo = self.RoleIndexInfoMap[RoleIndex]
  if not RoleInfo then
    _SP.Logger.LogFormat("c_UMG_MainHeadList_Mobile_V2:OnHPChange RoleInfo is nil, RoleIndex: %s", RoleIndex)
    return
  end
  local HeadController = self:GetHeadController(RoleInfo.SlotIndex)
  if HeadController and HP ~= LastHP then
    HeadController:UpdateHealthData(HP, MAXHP, false)
  end
end

function c_UMG_MainHeadList_Mobile_V2:OnHPPercentChanged()
  self:CheckHPIncreaseEvent()
end

function c_UMG_MainHeadList_Mobile_V2:CheckHPIncreaseEvent()
  if not self.bIsShow then
    return
  end
  local inst_id_list = self.PlayerDetailModule and self.PlayerDetailModule:GetCurrentTeamInstIDList()
  if type(inst_id_list) ~= "table" then
    return
  end
  if self.AttributeSystem then
    self.AttributeSystem:ClearHPPercentDiff()
  end
end

function c_UMG_MainHeadList_Mobile_V2:OnChangeRoleCD(Time, MaxTime)
end

function c_UMG_MainHeadList_Mobile_V2:OnRoleChanged(RoleIndex)
  if nil == RoleIndex then
    return
  end
  _SP.Logger.LogFormat("c_UMG_MainHeadList_Mobile_V2:OnRoleChanged CurSelectRealIndex: %s, RoleIndex: %s", self.CurSelectRealIndex, RoleIndex)
  self.CurSelectRealIndex = RoleIndex
  self:RefreshSelect()
end

function c_UMG_MainHeadList_Mobile_V2:RefreshSelect()
  for SlotIndex = 1, 4 do
    local SlotInfo = self.SlotIndexInfoMap[SlotIndex]
    local BindName = table.concat({
      "Overlay_Head0",
      SlotIndex,
      "_Visibility"
    })
    local IsBanned = self.BannedList[SlotIndex]
    if SlotInfo and 0 ~= SlotInfo.RoleID then
      local RoleID = SlotInfo.RoleID
      local IsShowHead = self:IsValidByRoleID(RoleID, IsBanned) and self.CurSelectRealIndex ~= SlotInfo.RealIndex
      self:SetWidgetLuaBindingValue(BindName, IsShowHead and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    else
      self:SetWidgetLuaBindingValue(BindName, UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_MainHeadList_Mobile_V2:OnWeaponUltimateCD(CurCD, MaxCD, RoleIndex)
  local RoleInfo = self.RoleIndexInfoMap[RoleIndex]
  if not RoleInfo then
    _SP.Logger.LogFormat("c_UMG_MainHeadList_Mobile_V2:OnWeaponUltimateCD RoleInfo is nil, RoleIndex: %s", RoleIndex)
    return
  end
  local HeadController = self:GetHeadController(RoleInfo.SlotIndex)
  if HeadController then
    HeadController:UpdateBigSkillData(CurCD, MaxCD)
  end
end

function c_UMG_MainHeadList_Mobile_V2:UpdateAdmissionState()
  for SlotIndex = 1, 4 do
    local HeadController = self.HeadControllerList[SlotIndex]
    if not HeadController then
      _SP.Logger.LogWarn("c_UMG_MainHeadList_Mobile_V2:UpdateAdmissionState HeadController is nil, SlotIndex: %s", SlotIndex)
    else
      HeadController:UpdateImageChangeShow(self.CanFight)
    end
  end
end

function c_UMG_MainHeadList_Mobile_V2:FindMobileHeadBySlotIndex(SlotIndex)
  return self.WidgetBP and self.WidgetBP["HeadBtn0" .. SlotIndex] or nil
end

function c_UMG_MainHeadList_Mobile_V2:FindPCHeadBySlotIndex(SlotIndex)
  return self.WidgetBP and self.WidgetBP["Overlay_Head0" .. SlotIndex] or nil
end

function c_UMG_MainHeadList_Mobile_V2:AddBarWidget(Widget, TeamIndex)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_MainHeadList_New_V2:AddBarWidget Widget is nil")
    return
  end
  if not TeamIndex then
    _SP.Logger.LogWarn("c_UMG_MainHeadList_New_V2:AddBarWidget TeamIndex is nil")
    return
  end
  local HeadItem = self.WidgetBP["HeadListItem0" .. TeamIndex]
  if not HeadItem then
    _SP.Logger.LogWarn("c_UMG_MainHeadList_New_V2:AddBarWidget HeadItem is nil, TeamIndex: %s", tostring(TeamIndex))
    return
  end
  local SkillContainer = HeadItem.Overlay_Skill_Mobile or nil
  if not SkillContainer then
    _SP.Logger.LogWarn("c_UMG_MainHeadList_New_V2:AddBarWidget SkillContainer is nil, TeamIndex: %s", tostring(TeamIndex))
    return
  end
  SkillContainer:AddChild(Widget)
end

function c_UMG_MainHeadList_Mobile_V2:InitGemSlotController()
  self.AvatarGemListControllerList = {}
  self.GemItemControllerIDList = {}
  if not self.bIsWantedPoster then
    return
  end
  local WantedPosterHUDModule = self:GetOtherSubModule("WantedPosterHUD")
  if not WantedPosterHUDModule then
    _SP.Logger.LogWarn("c_UMG_MainHeadList_Mobile_V2:InitGemSlotController WantedPosterHUD is nil")
    return
  end
  local GemItemInfo
  local WidgetPanelList = WantedPosterHUDModule.SubModuleConfig and WantedPosterHUDModule.SubModuleConfig.WidgetPanelList
  if WidgetPanelList then
    for _, PanelInfo in pairs(WidgetPanelList) do
      if PanelInfo.WidgetName == "UMG_WP_HilbertHUD_GemItem_Mobile" then
        GemItemInfo = {
          WidgetName = PanelInfo.WidgetName,
          WindowLayer = PanelInfo.WindowLayer,
          WidgetPath = PanelInfo.WidgetPath,
          ZOrder = PanelInfo.ZOrder
        }
        break
      end
    end
  end
  if not GemItemInfo then
    _SP.Logger.LogWarn("c_UMG_MainHeadList_Mobile_V2:InitGemSlotController GemItemInfo is nil")
    return
  end
  for SlotIndex = 2, 4 do
    _SP.UIManager.UILoader:LoadUserWidget_Dynamic(self.ParentSubModule, {GemItemInfo}, "UMG_WP_HilbertHUD_GemItem_Mobile", self, self.OnGemItemLoaded, SlotIndex)
  end
end

function c_UMG_MainHeadList_Mobile_V2:OnGemItemLoaded(HandleID, LoadedAssetList, SlotIndex)
  _SP.UIManager.UILoader:CreateUserWidget_Dynamic({HandleID}, true, self.ParentSubModule, self.ParentSubModule.ViewModelID, self, self.OnGemItemCreated, SlotIndex)
end

function c_UMG_MainHeadList_Mobile_V2:OnGemItemCreated(ControllerIDList, SlotIndex)
  local ControllerID = ControllerIDList and ControllerIDList[1]
  if not ControllerID then
    return
  end
  local WidgetBP = self.ViewModel:GetWidgetBlueprintObjectByID(ControllerID)
  if not WidgetBP then
    _SP.Logger.LogWarn("c_UMG_MainHeadList_Mobile_V2:OnGemItemCreated WidgetBP is nil, SlotIndex: %s", SlotIndex)
    return
  end
  WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local HeadController = self:GetHeadController(SlotIndex)
  local OverlayHilbert = HeadController and HeadController.WidgetBP and HeadController.WidgetBP.Overlay_Hilbert
  if OverlayHilbert then
    OverlayHilbert:AddChild(WidgetBP)
  end
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    local AvatarGemListController = PlatformUIModule:GetWidgetController("WantedPoster_AvatarGemList", WidgetBP, false)
    if AvatarGemListController then
      self.AvatarGemListControllerList[SlotIndex] = AvatarGemListController
    end
  end
  self.GemItemControllerIDList[SlotIndex] = ControllerID
  self:RefreshWantedPosterGemData()
end

function c_UMG_MainHeadList_Mobile_V2:UnInitGemSlotController()
  if self.AvatarGemListControllerList then
    for _, AvatarGemListController in pairs(self.AvatarGemListControllerList) do
      if AvatarGemListController then
        AvatarGemListController:Release()
      end
    end
    self.AvatarGemListControllerList = nil
  end
  if self.GemItemControllerIDList then
    for SlotIndex, ControllerID in pairs(self.GemItemControllerIDList) do
      if ControllerID then
        _SP.UIManager.UILoader:DestroyCreatedUserWidget(ControllerID)
      end
    end
    self.GemItemControllerIDList = nil
  end
end

function c_UMG_MainHeadList_Mobile_V2:OnTmpTeamGemDataChange()
  self:RefreshWantedPosterGemData()
end

function c_UMG_MainHeadList_Mobile_V2:RefreshWantedPosterGemData()
  if not self.bIsWantedPoster then
    return
  end
  if not self.MaxGemNumListLoaded and self.WantedPosterGameplayModule then
    local WantedPosterID = self.WantedPosterGameplayModule:GetWantedPosterID() or 0
    if WantedPosterID > 0 then
      local Data = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, WantedPosterID)
      if Data and Data.WantedPosterID then
        local teamData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable, Data.WantedPosterID)
        if teamData and teamData.GemLimit then
          self.MaxGemNumList = teamData.GemLimit
          self.MaxGemNumListLoaded = true
        end
      end
    end
  end
  local bShowGem = _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Normal
  local TeamGemData
  if self.WantedPosterGemSystemModule then
    local ok, data = pcall(function()
      return self.WantedPosterGemSystemModule:GetTmpTeamGemData_WantedPoster()
    end)
    if ok then
      TeamGemData = data
    end
  end
  for SlotIndex = 2, 4 do
    local HeadListItemWidget = self.WidgetBP and self.WidgetBP["HeadListItem0" .. SlotIndex]
    if HeadListItemWidget and HeadListItemWidget.HealthBar then
      HeadListItemWidget.HealthBar:SetVisibility(bShowGem and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
    end
    local GemData = TeamGemData and TeamGemData[SlotIndex] or nil
    local MaxGemNum = self.MaxGemNumList and self.MaxGemNumList[SlotIndex] or 0
    local AvatarGemListController = self.AvatarGemListControllerList and self.AvatarGemListControllerList[SlotIndex]
    if AvatarGemListController then
      AvatarGemListController:RefreshGemData(bShowGem, MaxGemNum, GemData)
    end
  end
end

function c_UMG_MainHeadList_Mobile_V2:IsValidByRoleID(RoleID, IsBanned)
  if nil == RoleID or 0 == RoleID then
    return false
  end
  local RoleBaseInfo = self.PlayerDetailModule and self.PlayerDetailModule:GetCharacterData(RoleID)
  if not RoleBaseInfo then
    _SP.Logger.LogFormat("c_UMG_MainHeadList_Mobile_V2:IsValidByRoleID PlayerDetailModule:GetCharacterData nil roleID = %s", RoleID)
    return false
  end
  if IsBanned then
    _SP.Logger.LogFormat("c_UMG_MainHeadList_Mobile_V2:IsValidByRoleID IsBanned roleID = %s", RoleID)
    return false
  end
  return true
end

function c_UMG_MainHeadList_Mobile_V2:GetHeadController(SlotIndex)
  local HeadController = self.HeadControllerList[SlotIndex]
  if not HeadController then
    _SP.Logger.LogError("c_UMG_MainHeadList_New_V2:GetHeadController HeadController is nil, SlotIndex: %s", SlotIndex)
    return
  end
  return HeadController
end

function c_UMG_MainHeadList_Mobile_V2:CountActiveRoleNum()
  if not self.CharacterInfoSystem then
    return 0
  end
  local ActiveRoleNum = 0
  for i = 1, 4 do
    local bHas, CurHealth, MaxHealth = self.CharacterInfoSystem:GetCharacterHealthInfo(i - 1)
    if bHas and CurHealth and CurHealth >= 1 then
      ActiveRoleNum = ActiveRoleNum + 1
    end
  end
  return ActiveRoleNum
end

return c_UMG_MainHeadList_Mobile_V2
