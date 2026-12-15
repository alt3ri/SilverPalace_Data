local s_CSM_UIC_RoleWeapon = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_UIC_RoleWeapon:OnConstruct()
  self.OnWeaponAmmoChange = _SP.DeclarationUtil.LuaDelegate()
  self.OnWeaponUltimateCD = _SP.DeclarationUtil.LuaDelegate()
  self.OnWeaponAdmisChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.currentUltimateAmmo = {}
  self.curRoleID = 0
  self.curCanAdmis = false
  self.curCanAdmisState = 0
  self.canAdmisList = {}
end

function s_CSM_UIC_RoleWeapon:OnInitialize(waitingList)
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if not RoleManagerModule then
    _SP.Logger.LogError("s_CSM_UIC_RoleWeapon : RoleManagerModule is nil")
    return
  end
  self.CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
  if not self.CharacterOperatorSystem then
    _SP.Logger.LogError("s_CSM_UIC_RoleWeapon : CharacterOperatorSystem is nil")
    return
  end
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("s_CSM_UIC_SkillUIControl : PlayerDetailDataModule not found !")
    return
  end
  self.TeamData = self.PlayerDetailDataModule:GetSubModuleSystem("TeamData")
  if not self.TeamData then
    _SP.Logger.LogError("s_CSM_UIC_RoleWeapon : TeamData is nil")
    return
  end
  self.CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if self.CharacterInfo == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_UIC_RoleWeapon:OnCoreTick CharacterInfo is nil"))
    return
  end
  self.OnRoleChanged = self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:Register(self, self.OnRoleChanged)
  self.curRoleID = self.CharacterOperatorSystem:GetCurRoleID()
end

function s_CSM_UIC_RoleWeapon:OnUnInitialize()
  self.curRoleID = 0
  self.currentUltimateAmmo = {}
  if self.CharacterOperatorSystem then
    self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:UnRegister(self.OnRoleChanged)
  end
end

function s_CSM_UIC_RoleWeapon:OnRoleChanged()
  local curRoleId = self.CharacterOperatorSystem:GetCurRoleID()
  if self.curRoleID == curRoleId then
    return
  end
  self.curRoleID = curRoleId
end

function s_CSM_UIC_RoleWeapon:OnCoreTick(DeltaTime)
  if not self.PlayerDetailDataModule then
    return
  end
  local ModuleType = _SP.ModuleManager.CurrentModule:GetModuleType()
  local RoleList = self.PlayerDetailDataModule:GetCurrentTeamList()
  if not RoleList or 0 == #RoleList then
    return
  end
  local bWantedPoster = ModuleType == _SP.CommonDefine.ModuleType.WantedPoster
  if bWantedPoster then
    self.canAdmisList = {}
  end
  for i = 1, _SP.SPUtil.CountTableNum(RoleList) do
    local index = self.TeamData:GetCurrentCharacterSlotToIndex(i)
    if nil ~= index then
      local roleID = RoleList[i]
      local bHasAmmo, maxAmmo, currentAmmo = self.CharacterInfo:GetUltimateAmmoDepotByCharacterID_CPP(roleID)
      if bHasAmmo and self.currentUltimateAmmo[index] ~= currentAmmo then
        self.OnWeaponUltimateCD:ExecuteIfBind(currentAmmo, maxAmmo, index)
        self.currentUltimateAmmo[index] = currentAmmo
      end
    end
    if bWantedPoster then
      self.canAdmisList[i] = self.CharacterInfo:IsElementEnoughChangeCharacterSkillByID_CPP(i - 1)
    end
  end
  if not bWantedPoster then
    local CurRoleIndex = self.CharacterOperatorSystem:GetCurRoleIndex()
    if CurRoleIndex then
      local _, ResultList = self.CharacterInfo:IsElementEnoughChangeCharacterSkill_CPP()
      local bcanAdmis = ResultList[CurRoleIndex]
      if self.curCanAdmis ~= bcanAdmis then
        self.curCanAdmis = bcanAdmis
        self.OnWeaponAdmisChange:Broadcast(self.curCanAdmis)
      end
    end
  else
    local CanAdmisState = 0
    for i = 1, #self.canAdmisList do
      CanAdmisState = CanAdmisState * 10
      if self.canAdmisList[i] then
        CanAdmisState = CanAdmisState + 1
      end
    end
    if self.curCanAdmisState ~= CanAdmisState then
      self.curCanAdmisState = CanAdmisState
      self.OnWeaponAdmisChange:Broadcast(self.curCanAdmisState > 0, self.canAdmisList)
    end
  end
end

function s_CSM_UIC_RoleWeapon:GetCurCanAdmis()
  local ModuleType = _SP.ModuleManager.CurrentModule:GetModuleType()
  if ModuleType ~= _SP.CommonDefine.ModuleType.WantedPoster then
    return self.curCanAdmis
  else
    return self.curCanAdmisState > 0, self.canAdmisList
  end
end

function s_CSM_UIC_RoleWeapon:RegisterWeaponAdmisChange(luaobject, callback, ...)
  return self.OnWeaponAdmisChange:Register(luaobject, callback, ...)
end

function s_CSM_UIC_RoleWeapon:UnRegisterWeaponAdmisChange(bindId)
  self.OnWeaponAdmisChange:UnRegister(bindId)
end

return s_CSM_UIC_RoleWeapon
