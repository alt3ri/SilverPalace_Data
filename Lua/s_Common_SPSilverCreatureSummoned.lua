local s_Common_SPSilverCreatureSummoned = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local SilverCreatureSystemConfigID = 1
local SCSModuleConfig = require("Module/CommonSubModule/SubModule_SilverCreature/SMC_Common_SPSilverCreature")

function s_Common_SPSilverCreatureSummoned:GetUESilverCreatureSummonedManager()
  local SCSManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPSilverCreatureSummonedSystem.StaticClass())
  return SCSManager
end

function s_Common_SPSilverCreatureSummoned:OnConstruct()
  self.InFight = false
end

function s_Common_SPSilverCreatureSummoned:OnInitialize()
  if _SP.SceneManager ~= nil then
    self.SwitchLevelEventHandle = _SP.SceneManager.OnMainLevelSwitchStateChange:Register(self, self.OnMainLevelSwitchStateChange)
  else
    _SP.Logger.LogWarn(string.format("s_Common_SPSilverCreatureSummoned:OnConstruct, can't register OnMainLevelSwitchStateChange because can't find _SP.SceneManager"))
  end
  if nil ~= _SP.WorldStateSystem then
    self.BindID_EnterWorldState = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateEnter)
    self.BindID_LeaveWorldState = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnWorldStateLeave)
  end
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if not RoleManagerModule then
    _SP.Logger.LogError("s_Common_SPSilverCreatureSummoned : RoleManagerModule is nil")
    return
  end
  self.CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
  if not self.CharacterOperatorSystem then
    _SP.Logger.LogError("s_Common_SPSilverCreatureSummoned : CharacterOperatorSystem is nil")
    return
  end
  self.onRoleChanged = self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:Register(self, self.OnRoleChanged)
  self.SCSMaxNum = 1
  local MainModuleType = _SP.ModuleManager.CurrentModuleType
  if MainModuleType == _SP.CommonDefine.ModuleType.WantedPoster then
    local WantedPosterCreature = self:GetOtherSubModule("WantedPosterCreature")
    if nil ~= WantedPosterCreature then
      self.SCSMaxNum = WantedPosterCreature:GetCreatureMaxNum()
    end
  end
  self.SCSSlot = {}
end

function s_Common_SPSilverCreatureSummoned:OnUnInitialize()
  for i = 1, self.SCSMaxNum do
    if self.SCSSlot[i] ~= nil and nil ~= self.SCSSlot[i].Handle then
      self:RemoveSPSilverCreatureSummonedInternal(self.SCSSlot[i].Handle)
    end
  end
  self.SCSMaxNum = nil
  self.SCSSlot = nil
  self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:UnRegister(self.onRoleChanged)
  if nil ~= _SP.SceneManager and nil ~= self.SwitchLevelEventHandle then
    _SP.SceneManager.OnMainLevelSwitchStateChange:UnRegister(self.SwitchLevelEventHandle)
    self.SwitchLevelEventHandle = nil
  end
  if nil ~= _SP.WorldStateSystem then
    if nil ~= self.BindID_EnterWorldState then
      _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.BindID_EnterWorldState)
      self.BindID_EnterWorldState = nil
    end
    if nil ~= self.BindID_LeaveWorldState then
      _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.BindID_LeaveWorldState)
      self.BindID_LeaveWorldState = nil
    end
  end
end

function s_Common_SPSilverCreatureSummoned:OnMainLevelSwitchStateChange(SwitchToTargetModuleType, ArriveState, StateWaitingList)
  _SP.Logger.Log(string.format("s_Common_SPSilverCreatureSummoned:OnMainLevelSwitchStateChange, %s, %s", tostring(SwitchToTargetModuleType), tostring(ArriveState)))
  local SwitchState = UE.ESPGameMainLevelSwitchState
  if ArriveState == SwitchState.AfterTravelMainLevel then
  elseif SwitchState == SwitchState.BeforeTravelToEmptyLevel then
    if _SP.WorldStateSystem ~= nil then
      _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.BindID_EnterWorldState)
      _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.BindID_LeaveWorldState)
    end
    local SCSManager = self:GetUESilverCreatureSummonedManager()
    if nil ~= SCSManager then
      SCSManager:OnBeforeTravelToEmptyLevel()
    end
    if nil ~= _SP.SceneManager then
      _SP.SceneManager.OnMainLevelSwitchStateChange:UnRegister(self.SwitchLevelEventHandle)
    end
    self.SwitchLevelEventHandle = nil
  end
end

function s_Common_SPSilverCreatureSummoned:OnWorldStateEnter(FromWorldState, ToWorldState)
  if ToWorldState.EWS == UE.EWorldState.EWS_Fight then
    self:SCSEnterFight()
  end
end

function s_Common_SPSilverCreatureSummoned:OnWorldStateLeave(FromWorldState, ToWorldState)
  if FromWorldState.EWS == UE.EWorldState.EWS_Fight then
    self:SCSLeaveFight()
  end
end

function s_Common_SPSilverCreatureSummoned:AddSPSilverCreatureSummoned(Slot, SCSID, SCSNum, AttributeInitData, BuffEffectIDList, ExtraAffixIDList)
  if #self.SCSSlot > self.SCSMaxNum then
    _SP.Logger.LogWarn("s_Common_SPSilverCreatureSummoned AddSPSilverCreatureSummoned han reach max count.")
    return false
  end
  if self.SCSSlot[Slot] ~= nil then
    _SP.Logger.LogWarn("s_Common_SPSilverCreatureSummoned Slot " .. tostring(Slot) .. " has been used.")
    return false
  end
  self.SCSSlot[Slot] = {}
  self.SCSSlot[Slot].SCSID = SCSID
  local result = self:AddSPSilverCreatureSummonedInternal(Slot, SCSID, SCSNum, AttributeInitData, BuffEffectIDList, ExtraAffixIDList)
  if true ~= result then
    self.SCSSlot[Slot] = nil
  end
end

function s_Common_SPSilverCreatureSummoned:RemoveSPSilverCreatureSummoned(Slot)
  if self.SCSSlot[Slot] == nil then
    _SP.Logger.LogWarn("s_Common_SPSilverCreatureSummoned Slot " .. tostring(Slot) .. " has no silver creature.")
    return
  end
  local scs_hanle = self.SCSSlot[Slot].Handle
  if nil ~= scs_hanle then
    self:RemoveSPSilverCreatureSummonedInternal(Slot)
  else
    self.SCSSlot[Slot] = nil
  end
end

function s_Common_SPSilverCreatureSummoned:AddSPSilverCreatureSummonedInternal(Slot, SCSID, SCSNum, AttributeInitData, BuffEffectIDList, ExtraAffixIDList)
  local SCSGrowthTableType = _SP.DataManager.DBConfig.TableType.P_SilverCreatureGrowthTable
  if nil ~= SCSGrowthTableType then
    local SCSGrowthTable = _SP.DataManager:GetTable(SCSGrowthTableType)
    if nil == SCSGrowthTable[SCSID] then
      _SP.Logger.LogCfgError("P_SilverCreatureGrowthTable", SCSID, nil, "s_Common_SPSilverCreatureSummoned Can't find SilverCreature by id=%s", tostring(SCSID))
      return false
    end
    local SCSManager = self:GetUESilverCreatureSummonedManager()
    if nil ~= SCSManager then
      local AttackCylinderAngle = 0
      local AffixIDs = _SP.BaseType.TArray.New()
      local ElementType = _SP.DataManager.DataEnumTypeConfig.ElementType.Fire
      if type(ExtraAffixIDList) == "table" then
        for _, AffixID in pairs(ExtraAffixIDList) do
          AffixIDs:Add(AffixID)
        end
      end
      ElementType = SCSGrowthTable[SCSID].Element_Type
      if Slot <= #SCSModuleConfig.CylinderAngle then
        AttackCylinderAngle = SCSModuleConfig.CylinderAngle[Slot]
      end
      local handle = SCSManager:AddSilverCreatureSummoned(SCSID, Slot, SCSNum, SCSModuleConfig.FollowLockAdditionRadius, AttackCylinderAngle, AttributeInitData, _SP.TypeConversion.toUETArray(AffixIDs), BuffEffectIDList, ElementType - 1, _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.BigWorld)
      self.SCSSlot[Slot].Handle = handle
      if self.InFight then
        SCSManager:EnterFight(handle)
      end
      return true
    end
  end
  return false
end

function s_Common_SPSilverCreatureSummoned:RemoveSPSilverCreatureSummonedInternal(Slot)
  if self.SCSSlot ~= nil and self.SCSSlot[Slot] ~= nil then
    local scs_t = self.SCSSlot[Slot]
    if nil ~= scs_t then
      local SCSManager = self:GetUESilverCreatureSummonedManager()
      if nil ~= SCSManager then
        SCSManager:RemoveSilverCreatureSummoned(scs_t.Handle)
      end
    end
    self.SCSSlot[Slot] = nil
  end
end

function s_Common_SPSilverCreatureSummoned:SCSEnterFight()
  if not self.InFight then
    self.InFight = true
    local SCSManager = self:GetUESilverCreatureSummonedManager()
    if nil == SCSManager then
      return
    end
    if nil ~= self.SCSSlot then
      for k, v in pairs(self.SCSSlot) do
        if nil ~= v.Handle then
          SCSManager:EnterFight(v.Handle)
        end
      end
    end
  end
end

function s_Common_SPSilverCreatureSummoned:SCSLeaveFight()
  if self.InFight then
    self.InFight = false
    local SCSManager = self:GetUESilverCreatureSummonedManager()
    if nil == SCSManager then
      return
    end
    if nil ~= self.SCSSlot then
      for k, v in pairs(self.SCSSlot) do
        if nil ~= v.Handle then
          SCSManager:LeaveFight(v.Handle)
        end
      end
    end
  end
end

function s_Common_SPSilverCreatureSummoned:OnRoleChanged(index)
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    return
  end
  local SCSManager = self:GetUESilverCreatureSummonedManager()
  if nil == SCSManager then
    return
  end
  SCSManager:OnCharacterChanged()
end

function s_Common_SPSilverCreatureSummoned:SetMaxCreatureNum(num)
  self.SCSMaxNum = num
end

function s_Common_SPSilverCreatureSummoned:SetDefaultAttackSkillID(Slot, DefaultAttackSkillID)
  if not self.SCSSlot[Slot] then
    _SP.Logger.LogError("s_Common_SPSilverCreatureSummoned:SetDefaultAttackSkillID invalid slot")
    return
  end
  local SCSManager = self:GetUESilverCreatureSummonedManager()
  if nil ~= SCSManager then
    SCSManager:Debug_SetDefaultAttackSkillID(self.SCSSlot[Slot].Handle, DefaultAttackSkillID)
  end
end

return s_Common_SPSilverCreatureSummoned
