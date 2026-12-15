local s_CSM_IU_Data = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ItemEffectType = _SP.DataManager.DataEnumTypeConfig.ItemEffectType
local UseItemStep = {
  Validate = "Validate",
  SendRequest = "SendRequest",
  WaitServerResult = "WaitServerResult",
  PlaySuccessEffect = "PlaySuccessEffect"
}

function s_CSM_IU_Data:OnConstruct(waitingList)
  self.BuffDetailsPreview = nil
  self._outside_buff_update_handle = nil
  self.TeamBuffPreviewUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.UseContextUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:_ResetUseContext()
end

function s_CSM_IU_Data:OnInitialize(waitingList)
  self:_InitializeSystemFunctionHandle()
end

function s_CSM_IU_Data:OnInitializeNetworkData(waitingList)
end

function s_CSM_IU_Data:OnActive()
end

function s_CSM_IU_Data:OnClear(waitingList)
end

function s_CSM_IU_Data:OnUnInitialize()
  self:_ResetUseContext()
  self.BuffDetailsPreview = nil
  self.TeamBuffPreviewUpdateDelegate = nil
  self.UseContextUpdateDelegate = nil
  self._use_item_flow = nil
  self._handle_proxy = nil
end

function s_CSM_IU_Data:OnCoreTick(DeltaTime)
  if self._use_item_flow and self._use_item_flow:IsRunning() then
    self._use_item_flow:Tick(DeltaTime)
  end
end

function s_CSM_IU_Data:_ResetUseContext()
  self:_FinishUseItemFlow("ContextReset")
  self:_UnregisterUseContextUpdate()
  self:_UnregisterOutsideBuffUpdate()
  self._item_data = nil
  self._item_id = nil
  self._current_tab_name = nil
  self._role_id_list = {}
  self._role_hp_list = {}
  self._role_energy_list = {}
  self._reactor_data = {}
  self._selected_role_index = 1
  self._selected_count = 1
  self._team_buff_preview = nil
end

function s_CSM_IU_Data:_GetAuthoritativeItemData(ItemData)
  local PlayerDetailDataModule = self.ParentSubModule:GetPlayerDetailDataModule()
  if not ItemData or not PlayerDetailDataModule then
    return nil
  end
  local ItemID = ItemData.ItemID or ItemData.item_id
  if not ItemID then
    return nil
  end
  if PlayerDetailDataModule:IsTimedItem(ItemData) then
    return PlayerDetailDataModule:GetTimedItemGroup(ItemID, ItemData.expire_time)
  end
  return PlayerDetailDataModule:GetItemDataByID(ItemID)
end

function s_CSM_IU_Data:_GetStaticItemInfo()
  local ItemTableReader = self.ParentSubModule:GetItemTableReader()
  if not ItemTableReader or not self._item_id then
    return nil
  end
  return ItemTableReader:GetReadonlyItemInfoById(self._item_id)
end

function s_CSM_IU_Data:_GetStaticAttrData()
  local StaticItemInfo = self:_GetStaticItemInfo()
  return StaticItemInfo and StaticItemInfo.AttrData or nil
end

function s_CSM_IU_Data:_BuildRoleList()
  local PlayerDetailDataModule = self.ParentSubModule:GetPlayerDetailDataModule()
  self._role_id_list = {}
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_IU_Data:_BuildRoleList player detail data module is nil")
    return
  end
  local CurrentTeamList = PlayerDetailDataModule:GetCurrentTeamList()
  if not CurrentTeamList then
    _SP.Logger.LogWarn("s_CSM_IU_Data:_BuildRoleList current team is nil")
    return
  end
  for _, RoleID in ipairs(CurrentTeamList) do
    if RoleID and 0 ~= RoleID then
      self._role_id_list[#self._role_id_list + 1] = RoleID
    end
  end
end

function s_CSM_IU_Data:_CacheRoleInfo()
  local PlayerDetailDataModule = self.ParentSubModule:GetPlayerDetailDataModule()
  self._role_hp_list = {}
  self._role_energy_list = {}
  self._reactor_data = {}
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if not CharacterInfo then
    _SP.Logger.LogWarn("s_CSM_IU_Data:_CacheRoleInfo CharacterInfo is nil")
    return
  end
  for Index, RoleID in ipairs(self._role_id_list) do
    local HasHealth, CurrentHealth, MaxHealth = CharacterInfo:GetCharacterHealthInfo(Index - 1)
    if HasHealth then
      self._role_hp_list[Index] = {
        Current = CurrentHealth,
        Max = math.floor(MaxHealth)
      }
    end
    local HasAmmo, MaxAmmo, CurrentAmmo = CharacterInfo:GetUltimateAmmoDepotByCharacterID(RoleID)
    if HasAmmo and PlayerDetailDataModule then
      local CharacterID = PlayerDetailDataModule:GetCharacterIDByInstID(RoleID)
      self._role_energy_list[RoleID] = {
        Current = CurrentAmmo,
        Max = MaxAmmo,
        Icon = PlayerDetailDataModule:GetCharacterUltimateIconPathFromTable(CharacterID)
      }
    end
  end
  local IsAlive, ReactorTemp, ReactorResult = CharacterInfo:GetElementTemporalParams_CPP()
  if IsAlive and ReactorTemp then
    local ElementValues = {}
    local SumValue = 0
    for Index = 1, 7 do
      ElementValues[Index] = ReactorTemp.Value_1:Get(Index) + ReactorTemp.Value_2:Get(Index)
      SumValue = SumValue + ElementValues[Index]
    end
    local MaxElement = tonumber(ReactorTemp.CONST_MAX) or 0
    local CurrentStep = tonumber(ReactorResult and ReactorResult.RRP_ChargeStep) or 0
    if MaxElement > 0 and SumValue < MaxElement - 0.01 then
      CurrentStep = CurrentStep - 1
    end
    self._reactor_data = {
      ElementValues = ElementValues,
      SumValue = SumValue,
      MaxElement = MaxElement,
      CurrentStep = CurrentStep
    }
  end
end

function s_CSM_IU_Data:_RegisterOutsideBuffUpdate()
  local OutsideBuffModule = self.ParentSubModule:GetOutsideBuffModule()
  if self._outside_buff_update_handle or not OutsideBuffModule then
    return
  end
  self._outside_buff_update_handle = OutsideBuffModule:RegisterOnOutsideBuffUpdate(self, self.OnOutsideBuffUpdated)
end

function s_CSM_IU_Data:_UnregisterOutsideBuffUpdate()
  local OutsideBuffModule = self.ParentSubModule:GetOutsideBuffModule()
  if not self._outside_buff_update_handle or not OutsideBuffModule then
    self._outside_buff_update_handle = nil
    return
  end
  OutsideBuffModule:UnRegisterOnOutsideBuffUpdate(self._outside_buff_update_handle)
  self._outside_buff_update_handle = nil
end

function s_CSM_IU_Data:_RegisterUseContextUpdate()
  local PlayerDetailDataModule = self.ParentSubModule:GetPlayerDetailDataModule()
  if not PlayerDetailDataModule then
    return
  end
  if not self._bag_item_changed_handle then
    self._bag_item_changed_handle = PlayerDetailDataModule:RegisterOnBagItemChanged(self, self.OnBagItemChanged)
  end
  if not self._character_attribute_changed_handle then
    self._character_attribute_changed_handle = PlayerDetailDataModule:RegisterCharacterAttributeChangedDelegate(self, self.OnCharacterAttributeChanged)
  end
end

function s_CSM_IU_Data:_UnregisterUseContextUpdate()
  local PlayerDetailDataModule = self.ParentSubModule:GetPlayerDetailDataModule()
  if PlayerDetailDataModule then
    if self._bag_item_changed_handle then
      PlayerDetailDataModule:UnRegisterOnBagItemChanged(self._bag_item_changed_handle)
    end
    if self._character_attribute_changed_handle then
      PlayerDetailDataModule:UnRegisterCharacterAttributeChangedDelegate(self._character_attribute_changed_handle)
    end
  end
  self._bag_item_changed_handle = nil
  self._character_attribute_changed_handle = nil
end

function s_CSM_IU_Data:_BroadcastUseContextUpdate()
  if self.UseContextUpdateDelegate then
    self.UseContextUpdateDelegate:Broadcast()
  end
end

function s_CSM_IU_Data:BuildUseContext(ItemData, ExtraContext)
  local AuthoritativeData = self:_GetAuthoritativeItemData(ItemData)
  if not AuthoritativeData then
    _SP.Logger.LogWarn("s_CSM_IU_Data:BuildUseContext authoritative item data is nil")
    return false
  end
  self:_ResetUseContext()
  self._item_id = ItemData.ItemID or ItemData.item_id
  self._item_data = {}
  _SP.CopyTable(AuthoritativeData, self._item_data)
  self._current_tab_name = ExtraContext and ExtraContext.CurrentTabName or nil
  self:_BuildRoleList()
  self:_CacheRoleInfo()
  self:RefreshTeamBuffPreview()
  self:SelectFirstValidRole()
  if self:IsTeamBuffEffect() then
    self:_RegisterOutsideBuffUpdate()
  end
  self:_RegisterUseContextUpdate()
  return true
end

function s_CSM_IU_Data:ClearUseContext()
  self:_ResetUseContext()
end

function s_CSM_IU_Data:OnBagItemChanged(ChangedItemList)
  if not self._item_id or not ChangedItemList then
    return
  end
  local bCurrentItemChanged = false
  for _, ItemData in pairs(ChangedItemList) do
    local ItemID = ItemData and (ItemData.ItemID or ItemData.item_id)
    if ItemID == self._item_id then
      bCurrentItemChanged = true
      break
    end
  end
  if not bCurrentItemChanged then
    return
  end
  local AuthoritativeData = self:_GetAuthoritativeItemData(self._item_data)
  if not AuthoritativeData or (tonumber(AuthoritativeData.item_num) or 0) <= 0 then
    self._item_data = nil
    self:_BroadcastUseContextUpdate()
    return
  end
  self._item_data = {}
  _SP.CopyTable(AuthoritativeData, self._item_data)
  if self:GetEffectType() == ItemEffectType.LiquidSilver then
    self:_CacheRoleInfo()
  end
  self:_BroadcastUseContextUpdate()
end

function s_CSM_IU_Data:OnCharacterAttributeChanged()
  if not self._item_id then
    return
  end
  self:_CacheRoleInfo()
  self:SelectFirstValidRole()
  self:_BroadcastUseContextUpdate()
end

function s_CSM_IU_Data:GetItemData()
  return self._item_data
end

function s_CSM_IU_Data:GetItemID()
  return self._item_id
end

function s_CSM_IU_Data:GetEffectType()
  local StaticItemInfo = self:_GetStaticItemInfo()
  return StaticItemInfo and StaticItemInfo.EffectType or 0
end

function s_CSM_IU_Data:IsTeamBuffEffect()
  return self:GetEffectType() == ItemEffectType.TeamBuff
end

function s_CSM_IU_Data:IsShowTeam()
  if self:IsTeamBuffEffect() then
    return true
  end
  local AttrData = self:_GetStaticAttrData()
  return nil == AttrData or AttrData.IsTeam == true
end

function s_CSM_IU_Data:GetMainDescText()
  local OutsideBuffModule = self.ParentSubModule:GetOutsideBuffModule()
  local AttrData = self:_GetStaticAttrData()
  local BuffList = AttrData and AttrData.BuffList
  local BuffID = BuffList and BuffList[1]
  if not OutsideBuffModule or not BuffID then
    return ""
  end
  return OutsideBuffModule:GetBuffDescText(BuffID) or ""
end

function s_CSM_IU_Data:GetRoleList()
  return self._role_id_list
end

function s_CSM_IU_Data:GetRoleHPData(RoleIndex)
  return self._role_hp_list[RoleIndex]
end

function s_CSM_IU_Data:IsRoleDead(RoleIndex)
  local HPData = self._role_hp_list[RoleIndex]
  return nil ~= HPData and (HPData.Current or 0) <= 0
end

function s_CSM_IU_Data:GetRoleEnergyData(RoleID)
  return self._role_energy_list[RoleID]
end

function s_CSM_IU_Data:GetReactorData()
  return self._reactor_data
end

function s_CSM_IU_Data:GetSelectedRoleIndex()
  return self._selected_role_index
end

function s_CSM_IU_Data:SetSelectedRoleIndex(RoleIndex)
  self._selected_role_index = RoleIndex or 1
end

function s_CSM_IU_Data:GetSelectedCount()
  return self._selected_count
end

function s_CSM_IU_Data:SetSelectedCount(Count)
  local NewCount = math.floor(tonumber(Count) or 1)
  self._selected_count = math.max(1, math.min(NewCount, math.max(self:GetMaxUseCount(), 1)))
end

function s_CSM_IU_Data:IsRoleTargetValid(RoleIndex)
  if not self._role_id_list[RoleIndex] then
    return false
  end
  local HPData = self._role_hp_list[RoleIndex]
  local IsDead = nil ~= HPData and (HPData.Current or 0) <= 0
  local EffectType = self:GetEffectType()
  if EffectType == ItemEffectType.Blood then
    if self._item_data and 1 == self._item_data.Revive then
      return IsDead
    end
    return not IsDead
  end
  if EffectType == ItemEffectType.PermanentLiquid then
    return not IsDead
  end
  return true
end

function s_CSM_IU_Data:IsRolePreviewVisible(RoleIndex)
  return self:IsShowTeam() or self._selected_role_index == RoleIndex
end

function s_CSM_IU_Data:SelectFirstValidRole()
  if self:IsShowTeam() or self:GetEffectType() == ItemEffectType.LiquidSilver then
    self._selected_role_index = 1
    return
  end
  if self:IsRoleTargetValid(self._selected_role_index) then
    return
  end
  for Index = 1, #self._role_id_list do
    if self:IsRoleTargetValid(Index) then
      self._selected_role_index = Index
      return
    end
  end
  self._selected_role_index = 1
end

function s_CSM_IU_Data:GetRoleHPPreviewPercents(RoleIndex)
  local HPData = self._role_hp_list[RoleIndex]
  if not HPData or HPData.Max <= 0 then
    return 0, 0
  end
  local CurrentPercent = math.max(0, math.min(HPData.Current / HPData.Max, 1))
  local PreviewPercent = CurrentPercent
  if self:IsRolePreviewVisible(RoleIndex) and self:IsRoleTargetValid(RoleIndex) then
    local EffectValue = self:GetShowEffectValue()
    if type(EffectValue) == "number" then
      if EffectValue > 1 then
        PreviewPercent = (HPData.Current + EffectValue * self._selected_count) / HPData.Max
      else
        PreviewPercent = CurrentPercent + EffectValue * self._selected_count
      end
    end
  end
  return CurrentPercent, math.max(0, math.min(PreviewPercent, 1))
end

function s_CSM_IU_Data:GetRoleEnergyPreviewPercents(RoleIndex)
  local RoleID = self._role_id_list[RoleIndex]
  local EnergyData = RoleID and self._role_energy_list[RoleID]
  if not EnergyData or EnergyData.Max <= 0 then
    return nil, nil, EnergyData
  end
  local CurrentPercent = math.max(0, math.min(EnergyData.Current / EnergyData.Max, 1))
  local PreviewPercent = CurrentPercent
  if self:IsRolePreviewVisible(RoleIndex) and self:IsRoleTargetValid(RoleIndex) then
    local EffectValue = self:GetShowEffectValue()
    if type(EffectValue) == "table" then
      local HealValue = tonumber(EffectValue.HealValue) or 0
      local HealRatio = tonumber(EffectValue.HealRatio) or 0
      PreviewPercent = CurrentPercent + (HealValue / EnergyData.Max + HealRatio / 10000) * self._selected_count
    end
  end
  return CurrentPercent, math.max(0, math.min(PreviewPercent, 1)), EnergyData
end

function s_CSM_IU_Data:GetShowEffectValue()
  local ItemTableReader = self.ParentSubModule:GetItemTableReader()
  local OutsideBuffModule = self.ParentSubModule:GetOutsideBuffModule()
  if not ItemTableReader or not self._item_id then
    return nil
  end
  local ItemData = self:_GetStaticItemInfo()
  if not (ItemData and ItemData.AttrData) or not ItemData.Param then
    return nil
  end
  local EffectConfig = ItemTableReader:GetItemEffectTableDataByID(ItemData.Param[1])
  local BuffID = EffectConfig and EffectConfig.BuffList and EffectConfig.BuffList[1]
  if not BuffID or not OutsideBuffModule then
    return nil
  end
  local EffectType = self:GetEffectType()
  if EffectType == ItemEffectType.Blood then
    local HPInfo = OutsideBuffModule:FindHPHealInfo(BuffID)
    if not HPInfo then
      return 0
    end
    if HPInfo.HealValue and 0 ~= HPInfo.HealValue then
      return HPInfo.HealValue
    end
    if HPInfo.HealRatio and 0 ~= HPInfo.HealRatio then
      return HPInfo.HealRatio / 10000
    end
    return 0
  end
  if EffectType == ItemEffectType.LiquidSilver then
    return OutsideBuffModule:GetBuffTemporaryLiquidInfo(BuffID)
  end
  if EffectType == ItemEffectType.PermanentLiquid then
    local LiquidInfo = OutsideBuffModule:FindPermanentLiquidHealInfo(BuffID)
    if not LiquidInfo or 0 == _SP.SPUtil.CountTableNum(LiquidInfo) then
      return nil
    end
    return LiquidInfo
  end
  return nil
end

function s_CSM_IU_Data:GetReactorPreviewPercents()
  local SumValue = tonumber(self._reactor_data.SumValue) or 0
  local MaxElement = tonumber(self._reactor_data.MaxElement) or 0
  local EffectValue = self:GetShowEffectValue()
  if MaxElement <= 0 or type(EffectValue) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_IU_Data:GetReactorPreviewPercents invalid reactor data, ItemID=%s", tostring(self._item_id))
    return nil
  end
  local AddValuePerItem = 0
  for _, Value in pairs(EffectValue) do
    if type(Value) == "number" then
      AddValuePerItem = AddValuePerItem + Value / 10000
    end
  end
  local BaseValue = MaxElement / 3
  local FilledValue = SumValue >= MaxElement and BaseValue or SumValue % BaseValue
  return FilledValue / BaseValue, (FilledValue + AddValuePerItem * self._selected_count) / BaseValue
end

function s_CSM_IU_Data:RefreshTeamBuffPreview()
  local ItemTableReader = self.ParentSubModule:GetItemTableReader()
  local OutsideBuffModule = self.ParentSubModule:GetOutsideBuffModule()
  self._team_buff_preview = nil
  if not (self:IsTeamBuffEffect() and OutsideBuffModule and self._item_id) or not ItemTableReader then
    return nil
  end
  local ItemInfo = self:_GetStaticItemInfo()
  local EffectID = ItemInfo and ItemInfo.Param and ItemInfo.Param[1]
  local EffectInfo = EffectID and ItemTableReader:GetItemEffectTableDataByID(EffectID)
  local BuffList = EffectInfo and EffectInfo.BuffList
  local BuffID = BuffList and BuffList[#BuffList]
  if not BuffID then
    return nil
  end
  self._team_buff_preview = OutsideBuffModule:PreviewTeamBuffChange(BuffID)
  if self.BuffDetailsPreview then
    self.BuffDetailsPreview = self._team_buff_preview
  end
  return self._team_buff_preview
end

function s_CSM_IU_Data:GetTeamBuffPreview()
  return self._team_buff_preview
end

function s_CSM_IU_Data:IsTeamBuffReplacePreview()
  local OutsideBuffModule = self.ParentSubModule:GetOutsideBuffModule()
  local Preview = self._team_buff_preview
  if not Preview or not OutsideBuffModule then
    return false
  end
  return Preview.PreviewResult == OutsideBuffModule.TeamBuffChangePreviewResult.Replace
end

function s_CSM_IU_Data:GetReplaceBuffDescText()
  local OutsideBuffModule = self.ParentSubModule:GetOutsideBuffModule()
  local Preview = self._team_buff_preview
  if not (Preview and Preview.NewBuffDisplayInfo) or not OutsideBuffModule then
    return ""
  end
  local NewBuffID = Preview.NewBuffDisplayInfo.OutsideBuffData and Preview.NewBuffDisplayInfo.OutsideBuffData.ID
  if not NewBuffID then
    return ""
  end
  return OutsideBuffModule:GetBuffDescText(NewBuffID) or ""
end

function s_CSM_IU_Data:OnOutsideBuffUpdated()
  self:RefreshTeamBuffPreview()
  if self.TeamBuffPreviewUpdateDelegate then
    self.TeamBuffPreviewUpdateDelegate:Broadcast()
  end
end

function s_CSM_IU_Data:RegisterTeamBuffPreviewUpdateDelegate(lua_object, callback, ...)
  return self.TeamBuffPreviewUpdateDelegate:Register(lua_object, callback, ...)
end

function s_CSM_IU_Data:UnRegisterTeamBuffPreviewUpdateDelegate(bind_id)
  self.TeamBuffPreviewUpdateDelegate:UnRegister(bind_id)
end

function s_CSM_IU_Data:RegisterUseContextUpdateDelegate(lua_object, callback, ...)
  return self.UseContextUpdateDelegate:Register(lua_object, callback, ...)
end

function s_CSM_IU_Data:UnRegisterUseContextUpdateDelegate(bind_id)
  self.UseContextUpdateDelegate:UnRegister(bind_id)
end

function s_CSM_IU_Data:GetMaxUseCount()
  local AuthoritativeData = self:_GetAuthoritativeItemData(self._item_data)
  local HoldCount = tonumber(AuthoritativeData and AuthoritativeData.item_num) or 0
  HoldCount = math.max(0, math.floor(HoldCount))
  if HoldCount <= 0 then
    return 0
  end
  local MaxUseCount = HoldCount
  local UseLimit = tonumber(AuthoritativeData and AuthoritativeData.UseLimit) or 0
  if UseLimit > 0 then
    MaxUseCount = math.min(MaxUseCount, math.max(1, math.floor(UseLimit)))
  end
  local EffectType = self:GetEffectType()
  local EffectValue = self:GetShowEffectValue()
  local RequiredCount = 0
  if EffectType == ItemEffectType.LiquidSilver then
    local MaxElement = tonumber(self._reactor_data.MaxElement) or 0
    local SumValue = tonumber(self._reactor_data.SumValue) or 0
    if MaxElement <= 0 or type(EffectValue) ~= "table" then
      return MaxUseCount
    end
    local AddValuePerItem = 0
    for _, Value in pairs(EffectValue) do
      if type(Value) == "number" then
        AddValuePerItem = AddValuePerItem + Value / 10000
      end
    end
    if AddValuePerItem <= 0 then
      return MaxUseCount
    end
    RequiredCount = math.ceil(math.max(0, MaxElement - SumValue) / AddValuePerItem)
  elseif EffectType == ItemEffectType.Blood or EffectType == ItemEffectType.PermanentLiquid then
    local HasCalculatedRole = false
    local FirstIndex = self:IsShowTeam() and 1 or self._selected_role_index
    local LastIndex = self:IsShowTeam() and #self._role_id_list or FirstIndex
    for RoleIndex = FirstIndex, LastIndex do
      if self:IsRoleTargetValid(RoleIndex) then
        local RoleData
        local AddValuePerItem = 0
        if EffectType == ItemEffectType.Blood and type(EffectValue) == "number" then
          RoleData = self._role_hp_list[RoleIndex]
          if RoleData then
            AddValuePerItem = EffectValue > 1 and EffectValue or EffectValue * RoleData.Max
          end
        elseif EffectType == ItemEffectType.PermanentLiquid and type(EffectValue) == "table" then
          RoleData = self._role_energy_list[self._role_id_list[RoleIndex]]
          if RoleData then
            AddValuePerItem = (tonumber(EffectValue.HealValue) or 0) + RoleData.Max * (tonumber(EffectValue.HealRatio) or 0) / 10000
          end
        end
        if RoleData and RoleData.Max > 0 and AddValuePerItem > 0 then
          local RoleRequiredCount = math.ceil(math.max(0, RoleData.Max - RoleData.Current) / AddValuePerItem)
          RequiredCount = math.max(RequiredCount, RoleRequiredCount)
          HasCalculatedRole = true
        end
      end
    end
    if not HasCalculatedRole then
      return MaxUseCount
    end
  else
    return MaxUseCount
  end
  return math.min(MaxUseCount, math.max(1, RequiredCount))
end

function s_CSM_IU_Data:ValidateCommonUseConditions()
  local PlayerDetailDataModule = self.ParentSubModule:GetPlayerDetailDataModule()
  local PopupModule = self.ParentSubModule:GetPopupModule()
  if not (self._item_data and self._item_id) or not PlayerDetailDataModule then
    return false
  end
  local CurrentHoldCount
  if PlayerDetailDataModule:IsTimedItem(self._item_data) then
    local AuthoritativeData = self:_GetAuthoritativeItemData(self._item_data)
    CurrentHoldCount = AuthoritativeData and AuthoritativeData.item_num
  else
    CurrentHoldCount = PlayerDetailDataModule:GetItemCount(self._item_id)
  end
  CurrentHoldCount = tonumber(CurrentHoldCount) or 0
  if self._selected_count < 1 or CurrentHoldCount < self._selected_count or self._selected_count > self:GetMaxUseCount() then
    return false
  end
  local CDTime = self._item_data.CDData and self._item_data.CDData.CDTime
  if CDTime and CDTime > 0 then
    if not _SP.GameTimeClockSystem:IsServerTimeValid() then
      _SP.Logger.LogError("s_CSM_IU_Data:ValidateCommonUseConditions server time is invalid")
      return false
    end
    local RemainingTime = CDTime - _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
    if RemainingTime > 0 then
      if PopupModule then
        PopupModule:ShowToastWidgetByID(1010700127, _SP.LocalizeUtil.LocalizeMark(0), self._item_data.Name, RemainingTime)
      end
      return false
    end
  end
  local EffectType = self:GetEffectType()
  if not self:IsShowTeam() and (EffectType == ItemEffectType.Blood or EffectType == ItemEffectType.PermanentLiquid) and not self:IsRoleTargetValid(self._selected_role_index) then
    local RoleID = self._role_id_list[self._selected_role_index]
    if RoleID and PopupModule then
      local RoleName = PlayerDetailDataModule:GetCharacterName(RoleID)
      if EffectType == ItemEffectType.Blood and 1 == self._item_data.Revive then
        PopupModule:ShowToastWidgetByID(1010700129, nil, RoleName)
      else
        PopupModule:ShowToastWidgetByID(1010700128, nil, RoleName)
      end
    end
    return false
  end
  return true
end

function s_CSM_IU_Data:ValidateSatietyCondition()
  local ItemTableReader = self.ParentSubModule:GetItemTableReader()
  local PopupModule = self.ParentSubModule:GetPopupModule()
  if not self._item_id or not ItemTableReader then
    return false
  end
  local AttrData = self:_GetStaticAttrData()
  local IncreasePerItem = tonumber(AttrData and AttrData.Satiety) or 0
  if IncreasePerItem <= 0 then
    return true
  end
  local MaxSatiety = _SP.NetWork.ServerGlobalConfig.satiety_limit or 200
  local CurrentSatiety = _SP.NetWork:GetSatietyValue()
  if MaxSatiety < CurrentSatiety + IncreasePerItem * self._selected_count then
    if PopupModule then
      PopupModule:ShowToastWidgetByID(1010700085)
    end
    return false
  end
  return true
end

function s_CSM_IU_Data:OpenLimitConfirmDialog(Params)
  local PopupModule = self.ParentSubModule:GetPopupModule()
  if not (Params and Params.ContentID) or not PopupModule then
    _SP.Logger.LogWarn("s_CSM_IU_Data:OpenLimitConfirmDialog invalid params")
    return
  end
  local Content = _SP.MultiLanguageManager:GetLanguageTransData(Params.ContentID)
  if Params.ContentParam then
    Content = _SP.LocalizeUtil.FormatText(Content, Params.ContentParam)
  end
  PopupModule:OnOpenDialog({
    title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014),
    content = Content,
    confirmCallBack = Params.ConfirmCallBack,
    cancelCallBack = Params.CancelCallBack,
    luaObject = Params.LuaObject
  })
end

function s_CSM_IU_Data:TrackDialogView()
  if not self._item_id then
    return
  end
  local TeamParts = {}
  for _, RoleID in ipairs(self._role_id_list) do
    TeamParts[#TeamParts + 1] = tostring(RoleID)
  end
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.current_tab = tostring(self._current_tab_name)
  event_data.item_id = tonumber(self._item_id)
  event_data.team_info = "[" .. table.concat(TeamParts, ",") .. "]"
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Bag, config.SubCategoryType.Potion_Dialog_View, event_data)
end

function s_CSM_IU_Data:TrackConfirmClick(ButtonName)
  if not self._item_id then
    return
  end
  local RoleID = self._role_id_list[self._selected_role_index] or 0
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.current_tab = tostring(self._current_tab_name)
  event_data.button_name = tostring(ButtonName)
  event_data.item_id = tonumber(self._item_id)
  event_data.character_id = tonumber(self:IsShowTeam() and 0 or RoleID)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Bag, config.SubCategoryType.Potion_Confirm_Click, event_data)
end

function s_CSM_IU_Data:TrackConfirmSuccess(CharacterID)
  if not self._item_id then
    return
  end
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.current_tab = tostring(self._current_tab_name)
  event_data.button_name = "2"
  event_data.item_id = tonumber(self._item_id)
  event_data.character_id = tonumber(CharacterID or 0)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Bag, config.SubCategoryType.Potion_Confirm_Success, event_data)
end

function s_CSM_IU_Data:_BuildUseItemFlow()
  local flow = self.ParentSubModule:BuildBusinessFlow("ItemUseFlow")
  if not flow then
    _SP.Logger.LogError("s_CSM_IU_Data:_BuildUseItemFlow flow is nil")
    return nil
  end
  flow:RegisterStep(UseItemStep.Validate, self, self.FlowValidate)
  flow:RegisterStep(UseItemStep.SendRequest, self, self.FlowSendRequest)
  flow:RegisterStep(UseItemStep.WaitServerResult, self, self.FlowWaitServerResult, self.SubModuleConfig.UseResultTimeoutSeconds)
  flow:RegisterStepTimeout(UseItemStep.WaitServerResult, self.FlowWaitServerResultTimeout)
  flow:RegisterStep(UseItemStep.PlaySuccessEffect, self, self.FlowPlaySuccessEffect)
  flow:RegisterFinal(self, self.FlowFinal)
  return flow
end

function s_CSM_IU_Data:_FinishUseItemFlow(reason)
  if self._use_item_flow and self._use_item_flow:IsRunning() then
    self._use_item_flow:OnFlowFinish(reason)
  end
end

function s_CSM_IU_Data:StartUseItemFlow()
  local PlayerDetailDataModule = self.ParentSubModule:GetPlayerDetailDataModule()
  if not (self._item_data and self._item_id) or not PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_IU_Data:StartUseItemFlow no available use context, ItemID=%s", tostring(self._item_id))
    return false
  end
  if self._use_item_flow and self._use_item_flow:IsRunning() then
    _SP.Logger.LogWarn("s_CSM_IU_Data:StartUseItemFlow flow is already running, ItemID=%s", tostring(self._item_id))
    return false
  end
  if not self._use_item_flow then
    self._use_item_flow = self:_BuildUseItemFlow()
  end
  if not self._use_item_flow then
    return false
  end
  return self._use_item_flow:Execute()
end

function s_CSM_IU_Data:IsDuringUseItemFlow()
  return self._use_item_flow ~= nil and self._use_item_flow:IsRunning()
end

function s_CSM_IU_Data:FlowValidate(flow, step_name, action_name)
  if not self:ValidateCommonUseConditions() then
    _SP.Logger.LogWarn("s_CSM_IU_Data:FlowValidate invalid use condition, ItemID=%s", tostring(self._item_id))
    flow:OnFlowFinish("InvalidCondition")
    return
  end
  flow:OnStepFinish(step_name)
end

function s_CSM_IU_Data:FlowSendRequest(flow, step_name, action_name)
  local PlayerDetailDataModule = self.ParentSubModule:GetPlayerDetailDataModule()
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_IU_Data:FlowSendRequest player detail data module is nil")
    flow:OnFlowFinish("SendFailed")
    return
  end
  self:_RegisterUseResultHandles()
  local ItemUseData = {}
  _SP.CopyTable(self._item_data, ItemUseData)
  ItemUseData.item_num = self:GetSelectedCount()
  self._pending_use_character_id = self:_GetUseTargetCharacterID()
  local bSent = PlayerDetailDataModule:UseItemWithCharacterID(ItemUseData, self._pending_use_character_id)
  if not bSent then
    self._pending_use_character_id = nil
    _SP.Logger.LogWarn("s_CSM_IU_Data:FlowSendRequest request not sent, ItemID=%s count=%s", tostring(ItemUseData.item_id), tostring(ItemUseData.item_num))
    flow:OnFlowFinish("SendFailed")
    return
  end
  flow:OnStepFinish(step_name)
end

function s_CSM_IU_Data:FlowWaitServerResult(flow, step_name, action_name)
end

function s_CSM_IU_Data:FlowWaitServerResultTimeout(flow, step_name, action_name)
  _SP.Logger.LogError("s_CSM_IU_Data:FlowWaitServerResultTimeout use result timeout, ItemID=%s", tostring(self._item_id))
  flow:OnFlowFinish("ResponseTimeout")
end

function s_CSM_IU_Data:FlowPlaySuccessEffect(flow, step_name, action_name)
  if self._opened_controller then
    self._opened_controller:OnPlaySuccessEffect()
  end
  self:_OnUseItemSucceeded()
  flow:OnStepFinish(step_name)
end

function s_CSM_IU_Data:FlowFinal(flow, step_name, action_name)
  self:_UnregisterUseResultHandles()
  self._pending_use_character_id = nil
end

function s_CSM_IU_Data:_RegisterUseResultHandles()
  local PlayerDetailDataModule = self.ParentSubModule:GetPlayerDetailDataModule()
  if not PlayerDetailDataModule then
    return
  end
  self:_UnregisterUseResultHandles()
  self._use_success_handle = PlayerDetailDataModule:RegisterOnBagItemUsed(self, self.OnBagItemUsed)
  self._use_failed_handle = PlayerDetailDataModule:RegisterItemUseFailedEvt(self, self.OnBagItemUseFailed)
end

function s_CSM_IU_Data:_UnregisterUseResultHandles()
  local PlayerDetailDataModule = self.ParentSubModule:GetPlayerDetailDataModule()
  if PlayerDetailDataModule then
    if self._use_success_handle then
      PlayerDetailDataModule:UnRegisterOnBagItemUsed(self._use_success_handle)
    end
    if self._use_failed_handle then
      PlayerDetailDataModule:UnRegisterItemUseFailedEvt(self._use_failed_handle)
    end
  end
  self._use_success_handle = nil
  self._use_failed_handle = nil
end

function s_CSM_IU_Data:OnBagItemUsed()
  if not self._use_item_flow or not self._use_item_flow:IsCurrentStep(UseItemStep.WaitServerResult) then
    return
  end
  self._use_item_flow:OnStepFinish(UseItemStep.WaitServerResult)
end

function s_CSM_IU_Data:OnBagItemUseFailed(ret)
  if not self._use_item_flow or not self._use_item_flow:IsCurrentStep(UseItemStep.WaitServerResult) then
    return
  end
  _SP.Logger.LogWarn("s_CSM_IU_Data:OnBagItemUseFailed ItemID=%s result=%s", tostring(ret and ret.item_id or self._item_id), tostring(ret and ret.result))
  self._use_item_flow:OnFlowFinish("UseFailed")
end

function s_CSM_IU_Data:_OnUseItemSucceeded()
  local PlayerDetailDataModule = self.ParentSubModule:GetPlayerDetailDataModule()
  local PopupModule = self.ParentSubModule:GetPopupModule()
  local CharacterID = self._pending_use_character_id
  if self._item_data and 1 == self._item_data.Revive and CharacterID and PopupModule and PlayerDetailDataModule then
    PopupModule:ShowToastWidgetByID(1010700126, nil, PlayerDetailDataModule:GetCharacterName(CharacterID))
  end
  self:TrackConfirmSuccess(CharacterID)
  if self:IsTeamBuffEffect() then
    self:TryExitSystem()
  end
end

function s_CSM_IU_Data:_GetUseTargetCharacterID()
  if self:IsShowTeam() then
    return nil
  end
  local EffectType = self:GetEffectType()
  if EffectType == ItemEffectType.Blood or EffectType == ItemEffectType.PermanentLiquid then
    return self._role_id_list[self._selected_role_index]
  end
  return nil
end

function s_CSM_IU_Data:_InitializeSystemFunctionHandle()
  local SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ItemUseUI
  self._handle_proxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {SystemFunctionType = SystemFunctionType})
  if self._handle_proxy == nil then
    _SP.Logger.LogError("s_CSM_IU_Data:_InitializeSystemFunctionHandle failed SystemFunctionType=%s", tostring(SystemFunctionType))
  end
end

function s_CSM_IU_Data:_ParseActiveItemData(Params)
  local ActiveParams = nil ~= Params and Params.ActiveParams and Params.ActiveParams[self.SubModuleConfig.SystemFunctionGroupName] or nil
  if type(ActiveParams) ~= "table" then
    return nil, nil
  end
  local ItemData = ActiveParams
  if not ItemData.ItemID and not ItemData.item_id then
    ItemData = ActiveParams.ItemData or ActiveParams.ItemUseData or ActiveParams.Data
  end
  if type(ItemData) ~= "table" or not ItemData.ItemID and not ItemData.item_id then
    return nil, nil
  end
  local ExtraContext = {
    CurrentTabName = ActiveParams.CurrentTabName or ActiveParams.current_tab
  }
  return ItemData, ExtraContext
end

function s_CSM_IU_Data:_GetWidgetNameByContext()
  local Type2Widget = self.SubModuleConfig.Type2Widget or {}
  return Type2Widget[self:GetEffectType()]
end

function s_CSM_IU_Data:_CloseWidgetIfOpen(WidgetName)
  local ViewModel = self.ParentSubModule:GetViewModel()
  if not ViewModel or not WidgetName then
    return
  end
  local Controller = ViewModel:GetWidgetLuaObject(WidgetName)
  if Controller and Controller.bIsShow then
    ViewModel:CloseWidget(WidgetName)
  end
end

function s_CSM_IU_Data:TryExitSystem(DeActiveReason, DeActiveParams)
  if not self._handle_proxy then
    _SP.Logger.LogWarn("s_CSM_IU_Data:TryExitSystem handle proxy is nil")
    return false
  end
  return self._handle_proxy:TryExitSystem(DeActiveReason, DeActiveParams)
end

function s_CSM_IU_Data:OnSystemFunctionActive(Params, SystemFunctionType)
  local ItemData, ExtraContext = self:_ParseActiveItemData(Params)
  if not ItemData then
    _SP.Logger.LogWarn("s_CSM_IU_Data:OnSystemFunctionActive no available item params, ActiveParams=%s", _SP.TableToString(nil ~= Params and Params.ActiveParams or {}, 3))
    return
  end
  if not self:BuildUseContext(ItemData, ExtraContext) then
    _SP.Logger.LogWarn("s_CSM_IU_Data:OnSystemFunctionActive build use context failed, ItemData=%s", _SP.TableToString(ItemData, 3))
    return
  end
  local WidgetName = self:_GetWidgetNameByContext()
  if not WidgetName then
    _SP.Logger.LogWarn("s_CSM_IU_Data:OnSystemFunctionActive no widget mapped, ItemID=%s EffectType=%s", tostring(self._item_id), tostring(self:GetEffectType()))
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_IU_Data:OnSystemFunctionActive open ItemUse widget=%s ItemID=%s EffectType=%s", tostring(WidgetName), tostring(self._item_id), tostring(self:GetEffectType()))
  self._opened_widget_name = WidgetName
  self.ParentSubModule:OpenWidget(WidgetName)
  local ViewModel = self.ParentSubModule:GetViewModel()
  local Controller = ViewModel and ViewModel:GetWidgetLuaObject(WidgetName)
  self._opened_controller = Controller
  if Controller then
    Controller:OnShowItemData(ItemData)
  end
  self:TrackDialogView()
end

function s_CSM_IU_Data:OnSystemFunctionDeActive(Params, SystemFunctionType)
  _SP.Logger.LogWithGFrameNumber("s_CSM_IU_Data:OnSystemFunctionDeActive SystemFunctionType=%s", tostring(SystemFunctionType))
  self:_CloseWidgetIfOpen("UMG_Bag_BuffDetails")
  self.BuffDetailsPreview = nil
  if self._opened_widget_name then
    self:_CloseWidgetIfOpen(self._opened_widget_name)
    self._opened_widget_name = nil
  end
  self._opened_controller = nil
  self:ClearUseContext()
end

return s_CSM_IU_Data
