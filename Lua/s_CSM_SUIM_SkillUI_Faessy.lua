local s_CSM_SUIM_SkillUI_Faessy = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/s_CSM_SUIM_SkillUI_Base")
local WeaponIdInfo = {
  NormalEnergyBar = {WeaponIndex = 0, DepotID = 101401},
  ShieldEnergyBar = {WeaponIndex = 0, DepotID = 101403}
}
local CHARACTER_ID = 1014

function s_CSM_SUIM_SkillUI_Faessy:OnInitialize()
  self.Super.Super:OnInitialize()
  self.WidgetList = self:GetTableReader():GetWidgetList(self.SubSystemName)
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if RoleManagerModule then
    self.CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
    if self.CharacterOperatorSystem then
      self.onRoleChangedHandle = self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:Register(self, self.OnRoleChanged)
    else
      _SP.Logger.LogError("s_CSM_SUIM_SkillUI_Faessy:OnInitialize CharacterOperatorSystem is nil")
    end
  end
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogFormat("s_CSM_SUIM_SkillUI_Faessy:OnInitialize PlayerDetailDataModule nil")
    return
  end
  self.OnCharacterToBackStageHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnCharacterToBackStage, self, self.OnCharacterToBackStage)
  self.OnCharacterToForegroundHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnCharacterToForeground, self, self.OnCharacterToForeground)
end

function s_CSM_SUIM_SkillUI_Faessy:OnUnInitialize()
  if self.CharacterOperatorSystem and self.onRoleChangedHandle then
    self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:UnRegister(self.onRoleChangedHandle)
    self.onRoleChangedHandle = nil
  end
  if self.OnCharacterToBackStageHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnCharacterToBackStageHandle)
    self.OnCharacterToBackStageHandle = nil
  end
  if self.OnCharacterToForegroundHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnCharacterToForegroundHandle)
    self.OnCharacterToForegroundHandle = nil
  end
  self:ClearNavTrack()
  self.Super.Super:OnUnInitialize()
end

function s_CSM_SUIM_SkillUI_Faessy:ClearNavTrack()
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  if not NavModule then
    return
  end
  if self.initSticker and self.instID then
    NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.FaessySticker, self.instID)
    self.initSticker = false
  end
  if self.CurLockedList and next(self.CurLockedList) ~= nil then
    for k, v in pairs(self.CurLockedList) do
      NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.FaessyAiming, v)
    end
    self.CurLockedList = {}
  end
end

function s_CSM_SUIM_SkillUI_Faessy:IsFaessyPawnID(PawnID)
  return PawnID == self:GetCharacterPawnID(CHARACTER_ID)
end

function s_CSM_SUIM_SkillUI_Faessy:OnCharacterToForeground(PawnID)
  if self:IsFaessyPawnID(PawnID) and not self.initSticker then
    self:InitSticker(true)
  end
end

function s_CSM_SUIM_SkillUI_Faessy:OnCharacterToBackStage(PawnID)
  if self:IsFaessyPawnID(PawnID) and self.initSticker then
    self:InitSticker(false)
  end
end

function s_CSM_SUIM_SkillUI_Faessy:OnRoleChanged(index)
  if not self.CharacterOperatorSystem or not self.PlayerDetailDataModule then
    return
  end
  local curRoleID = self.CharacterOperatorSystem:GetCurRoleID()
  if not curRoleID then
    return
  end
  local curCharacterData = self.PlayerDetailDataModule:GetCharacterData(curRoleID)
  if not curCharacterData then
    return
  end
  if curCharacterData.character_id == CHARACTER_ID then
  elseif curCharacterData.character_id ~= CHARACTER_ID and self.CurLockedList and next(self.CurLockedList) ~= nil then
    local NavModule = self:GetOtherSubModule("NavigationSubModule")
    for k, v in pairs(self.CurLockedList) do
      NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.FaessyAiming, v)
    end
    self.CurLockedList = {}
  end
end

function s_CSM_SUIM_SkillUI_Faessy:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
  local UpdateUIInfoParamTab = {}
  local bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.NormalEnergyBar.DepotID, WeaponIdInfo.NormalEnergyBar.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[1] = EnergyAmmoCur
    UpdateUIInfoParamTab[2] = EnergyAmmoMax
  else
    _SP.Logger.LogWarn(string.format("s_CSM_SUIM_SkillUI_Faessy:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed NormalEnergyBar"))
    return
  end
  bHasAmmoEnergy, EnergyAmmoCur, EnergyAmmoMax = CharacterInfo:GetWeaponDepotAllBulletEnergy(nil, nil, WeaponIdInfo.ShieldEnergyBar.DepotID, WeaponIdInfo.ShieldEnergyBar.WeaponIndex)
  if bHasAmmoEnergy then
    UpdateUIInfoParamTab[3] = EnergyAmmoCur
    UpdateUIInfoParamTab[4] = EnergyAmmoMax
  else
    _SP.Logger.LogWarn(string.format("s_CSM_SUIM_SkillUI_Faessy:UpdateEnergyInfoByTick GetWeaponDepotAllBulletEnergy failed ShieldEnergyBar"))
    return
  end
  local c_UMG_Energy = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.EnergyPercentUI)
  if not c_UMG_Energy then
    return
  end
  c_UMG_Energy:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, TickDeltaTime)
  local IsAffected = CharacterInfo:IsCurrentCharacterSpecialTagEnabled(1014004)
  c_UMG_Energy:OnAffectedInCharging(IsAffected)
  local bRightSkill = CharacterInfo:IsPlayerCastingSkill(1014400201, false)
  c_UMG_Energy:OnRightSkill(bRightSkill)
  local bCrosshair = CharacterInfo:IsCurrentCharacterSpecialTagEnabled(1014002)
  c_UMG_Energy:OnCrosshair(bCrosshair)
  local c_UMG_Extra = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.ExtraEffectUI)
  if c_UMG_Extra then
    c_UMG_Extra:UpdateExtraCrosshair(CharacterInfo)
  end
  if bCrosshair or self.CurLockedList and next(self.CurLockedList) ~= nil then
    self:UpdateLockTrackByTargetList(CharacterInfo)
  end
end

function s_CSM_SUIM_SkillUI_Faessy:_buildSet(list)
  local set = {}
  for k, v in pairs(list) do
    set[v] = true
  end
  return set
end

function s_CSM_SUIM_SkillUI_Faessy:_diffIntList(newList, oldList)
  newList = newList or {}
  oldList = oldList or {}
  local newSet = self:_buildSet(newList)
  local oldSet = self:_buildSet(oldList)
  local added = {}
  local removed = {}
  for k, v in pairs(newList) do
    if not oldSet[v] then
      table.insert(added, v)
    end
  end
  for k, v in pairs(oldList) do
    if not newSet[v] then
      table.insert(removed, v)
    end
  end
  return added, removed
end

function s_CSM_SUIM_SkillUI_Faessy:UpdateLockTrackByTargetList(CharacterInfo)
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  local bHas, UIDList = CharacterInfo:GetFaessyPreviewTargetList()
  if bHas then
    self.LockedUIDList = UIDList:ToTable()
    local AddList, RemoveList = self:_diffIntList(self.LockedUIDList, self.CurLockedList)
    self.CurLockedList = self.LockedUIDList
    for k, v in pairs(RemoveList) do
      NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.FaessyAiming, v)
    end
    for k, v in pairs(AddList) do
      local NavParam = NavModule:GetNavParam()
      NavParam.WorldID = _SP.ModuleManager:GetSubModule("WorldRegionModule"):GetCurrentWorldID()
      NavParam.bAutoExitNav = false
      NavParam.bTrackOnBorder = true
      NavParam.ConsumerID = v
      NavParam.SocketName = "soc_lookat_UI"
      NavParam.FunctionConsumerType = UE.ESPActorType.e_at_Monster
      NavModule:SetNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.FaessyAiming, v, NavParam)
    end
  elseif self.CurLockedList and next(self.CurLockedList) ~= nil then
    for k, v in pairs(self.CurLockedList) do
      NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.FaessyAiming, v)
    end
    self.CurLockedList = {}
  end
end

function s_CSM_SUIM_SkillUI_Faessy:InitSticker(bInit)
  if not self.PlayerDetailDataModule then
    return
  end
  if bInit then
    local NewInstID = self:GetCurrentCharacterInstID(CHARACTER_ID)
    if not NewInstID or 0 == NewInstID then
      _SP.Logger.LogFormat("s_CSM_SUIM_SkillUI_Faessy:InitSticker instID nil")
      return
    end
    local NavModule = self:GetOtherSubModule("NavigationSubModule")
    self.instID = NewInstID
    local NavParam = NavModule:GetNavParam()
    NavParam.WorldID = _SP.ModuleManager:GetSubModule("WorldRegionModule"):GetCurrentWorldID()
    NavParam.bAutoExitNav = false
    NavParam.bTrackOnBorder = true
    NavParam.ConsumerID = self.instID
    NavParam.SocketName = "soc_head_effect"
    NavParam.FunctionConsumerType = UE.ESPActorType.e_at_Player
    NavModule:SetNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.FaessySticker, self.instID, NavParam)
    self.initSticker = true
  else
    local NavModule = self:GetOtherSubModule("NavigationSubModule")
    if self.instID then
      NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.FaessySticker, self.instID)
    end
    self.initSticker = false
  end
end

return s_CSM_SUIM_SkillUI_Faessy
