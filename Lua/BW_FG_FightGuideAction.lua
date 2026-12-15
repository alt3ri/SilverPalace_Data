local BW_FG_FightGuideAction = {}
local EFightGuideAction = _SP.DataManager.DataEnumTypeConfig.EFightGuideAction

function BW_FG_FightGuideAction:OnConstruct(FightGuideSystem, GuideID, ActionType)
  self.System = FightGuideSystem
  self.GuideID = GuideID
  self.ActionType = ActionType
  self.ActionMap = {
    [EFightGuideAction.InputStateKeyWhitelist] = self.InputStateKeyWhitelist,
    [EFightGuideAction.StopTime] = self.StopTime,
    [EFightGuideAction.TimeDilation] = self.TimeDilation,
    [EFightGuideAction.UIGuide] = self.StartUIGuide,
    [EFightGuideAction.ChargeUltimate] = self.ChargeUltimate,
    [EFightGuideAction.ChargeReactor] = self.ChargeReactor,
    [EFightGuideAction.ChargeDepot] = self.ChargeDepot,
    [EFightGuideAction.UIState] = self.UIStateChange,
    [EFightGuideAction.StopUIGuide] = self.StopUIGuide,
    [EFightGuideAction.SetIsNewTutorial] = self.SetIsNewTutorial,
    [EFightGuideAction.EnemySetUnexecutable] = self.SetUnexecutable,
    [EFightGuideAction.SwitchMuninHugin] = self.SwitchMuninHugin,
    [EFightGuideAction.ShowAdaptiveDifficulty] = self.ShowAdaptiveDifficulty,
    [EFightGuideAction.ChangeAdaptiveDifficulty] = self.ChangeAdaptiveDifficulty,
    [EFightGuideAction.SetCharacterDepotEnergy] = self.SetCharacterDepotEnergy,
    [EFightGuideAction.AdaptiveDifficultyDisableSwitchCharacter] = self.AdaptiveDifficultyDisableSwitchCharacter,
    [EFightGuideAction.PauseUIGuideEventListening] = self.PauseUIGuideEventListening
  }
end

function BW_FG_FightGuideAction:OnAction(...)
  _SP.Logger.LogFormat("BW_FG_FightGuideAction:OnAction Executing guide action for GuideID: %s, ActionType: %s", self.GuideID, self.ActionType)
  local Action = self.ActionMap[self.ActionType]
  if not Action then
    _SP.Logger.LogError("BW_FG_FightGuideAction:OnAction GuideID: %s, ActionType: %s not found in ActionMap", self.GuideID, self.ActionType)
    return
  end
  Action(self, ...)
end

function BW_FG_FightGuideAction:InputStateKeyWhitelist(Args)
  _SP.Logger.LogFormat("BW_FG_FightGuideAction:InputStateKeyWhitelist GuideID: %s, ActionType: %s", self.GuideID, self.ActionType)
  local InputSystemSubModule = self.System:GetOtherSubModule("InputSystem")
  if not InputSystemSubModule then
    _SP.Logger.LogError("BW_FG_FightGuideAction:InputStateKeyWhitelist - InputSystemSubModule is nil")
    return
  end
  InputSystemSubModule:FreezePlayControlState(_SP.DataManager.DataEnumTypeConfig.InputStateForPlayControl.NewPlayerGuideInFight)
  local EResetFlag = self.System:GetResetFlagDefine()
  self.System:SetResetFlag(EResetFlag.Input, true)
  if not Args then
    _SP.Logger.LogFormat("BW_FG_FightGuideAction:InputStateKeyWhitelist - Freeze all key")
    return
  end
  for k, v in pairs(Args) do
    local LogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey[v]
    if not LogicKey then
      _SP.Logger.LogError("BW_FG_FightGuideAction:InputStateKeyWhitelist - LogicKey invalid. LogicKey: %s", v)
    else
      InputSystemSubModule:SetPlayControlKeyEnableAtStateToCPP(true, _SP.DataManager.DataEnumTypeConfig.InputStateForPlayControl.NewPlayerGuideInFight, LogicKey)
    end
  end
end

function BW_FG_FightGuideAction:StopTime(Args)
  _SP.Logger.LogFormat("BW_FG_FightGuideAction:StopTime GuideID: %s, ActionType: %s", self.GuideID, self.ActionType)
  local TimeDilation = self.System:GetOtherSubModule("TimeDilation")
  if not TimeDilation then
    _SP.Logger.LogError("BW_FG_FightGuideAction:StopTime TimeDilation invalid")
    return
  end
  local EResetFlag = self.System:GetResetFlagDefine()
  local IsStop = math.tointeger(Args[1])
  if 0 == IsStop then
    TimeDilation:CancelGamePause(_SP.CommonDefine.PauseGameReason.NewPlayerGuide)
    self.System:SetResetFlag(EResetFlag.StopTime, false)
  else
    TimeDilation:RequestGamePause(_SP.CommonDefine.PauseGameReason.NewPlayerGuide)
    self.System:SetResetFlag(EResetFlag.StopTime, true)
  end
end

function BW_FG_FightGuideAction:TimeDilation(Args)
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if not RoleManager then
    _SP.Logger.LogError("BW_FG_FightGuideAction:TimeDilation TimeDilation invalid")
    return
  end
  local duration = tonumber(Args[1]) or 0
  local curve_name = Args[2] or ""
  _SP.Logger.LogFormat("BW_FG_FightGuideAction:TimeDilation GuideID: %s, ActionType: %s, Duration: %s, Strategy: %s", self.GuideID, self.ActionType, duration, curve_name)
  if duration > 0 then
    RoleManager:RequestGuideTimeDilation(duration, curve_name)
  else
    RoleManager:RequestCancelGuideTimeDilation()
  end
end

function BW_FG_FightGuideAction:StartUIGuide(Args)
  _SP.Logger.LogFormat("BW_FG_FightGuideAction:StartUIGuide GuideID: %s, ActionType: %s", self.GuideID, self.ActionType)
  local UIGuideModule = self.System:GetOtherSubModule("Guide")
  if not UIGuideModule then
    _SP.Logger.LogError("BW_FG_FightGuideAction:StartUIGuide - UIGuideModule is nil")
    return
  end
  if not Args or 0 == #Args then
    _SP.Logger.LogError("BW_FG_FightGuideAction:StartUIGuide - Args is nil or empty")
    return
  end
  local UIGuideID = math.tointeger(Args[1])
  if type(UIGuideID) ~= "number" then
    _SP.Logger.LogError("BW_FG_FightGuideAction:StartUIGuide - invalid UIGuideID: %s", tostring(Args[1]))
    return
  end
  local b_start_ok = UIGuideModule:StartGuide(UIGuideID)
  local b_guiding = UIGuideModule:IsGuiding(UIGuideID)
  local b_waiting = UIGuideModule:IsWaiting(UIGuideID)
  if not b_start_ok and not b_guiding and not b_waiting then
    _SP.Logger.LogWarn("BW_FG_FightGuideAction:StartUIGuide - not started, GuideID: %s, UIGuideID: %s", self.GuideID, tostring(UIGuideID))
    return
  end
  _SP.Logger.LogFormat("BW_FG_FightGuideAction:StartUIGuide - UIGuideID: %s, StartOK: %s, IsGuiding: %s, IsWaiting: %s", tostring(UIGuideID), tostring(b_start_ok), tostring(b_guiding), tostring(b_waiting))
  self.System:RecordStartedUIGuide(UIGuideID)
end

function BW_FG_FightGuideAction:StopUIGuide(Args)
  _SP.Logger.LogFormat("BW_FG_FightGuideAction:StopUIGuide GuideID: %s, ActionType: %s", self.GuideID, self.ActionType)
  local UIGuideModule = self.System:GetOtherSubModule("Guide")
  if not UIGuideModule then
    _SP.Logger.LogError("BW_FG_FightGuideAction:StopUIGuide - UIGuideModule is nil")
    return
  end
  local UIGuideID = math.tointeger(Args and Args[1])
  if type(UIGuideID) ~= "number" then
    _SP.Logger.LogError("BW_FG_FightGuideAction:StopUIGuide - invalid UIGuideID: %s", tostring(Args and Args[1]))
    return
  end
  local SkipTransition = 1 ~= tonumber(Args and Args[2])
  local ReasonParam = SkipTransition and {SkipTransition = true} or nil
  UIGuideModule:StopGuide(UIGuideID, _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Normal, ReasonParam)
  self.System:RemoveStartedUIGuide(UIGuideID)
end

function BW_FG_FightGuideAction:SetIsNewTutorial(Args)
  if not Args or 0 == #Args then
    _SP.Logger.LogError("BW_FG_FightGuideAction:SetIsNewTutorial - Args is nil or empty")
    return
  end
  _SP.Logger.LogFormat("BW_FG_FightGuideAction:SetIsNewTutorial GuideID: %s, ActionType: %s", self.GuideID, self.ActionType)
  local IsNewTutorial = 1 == math.tointeger(Args[1])
  local BattleMonsterModule = self.System:GetOtherSubModule("BattleMonsterSubModule")
  if BattleMonsterModule then
    BattleMonsterModule:SetIsNewTutorial(IsNewTutorial, 2)
  end
end

function BW_FG_FightGuideAction:SetUnexecutable(Args)
  if not Args or 0 == #Args then
    _SP.Logger.LogError("BW_FG_FightGuideAction:SetUnexecutable - Args is nil or empty")
    return
  end
  local IsUnexecutable = 1 == math.tointeger(Args[1])
  _SP.Logger.LogFormat("BW_FG_FightGuideAction:SetUnexecutable GuideID: %s, ActionType: %s", self.GuideID, self.ActionType, IsUnexecutable)
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if RoleManager then
    RoleManager:SetMonsterUnexecutable(IsUnexecutable)
  end
end

function BW_FG_FightGuideAction:SwitchMuninHugin(Args)
  _SP.Logger.LogFormat("BW_FG_FightGuideAction:SwitchMuninHugin GuideID: %s, ActionType: %s", self.GuideID, self.ActionType)
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if RoleManager then
    RoleManager:SwitchToMuninHuginChange()
  end
end

function BW_FG_FightGuideAction:ShowAdaptiveDifficulty(Args)
  _SP.Logger.LogFormat("BW_FG_FightGuideAction:ShowAdaptiveDifficulty GuideID: %s, ActionType: %s", self.GuideID, self.ActionType)
  local BattleCommon = self.System:GetOtherSubModule("BattleCommon")
  if not BattleCommon then
    _SP.Logger.LogError("BW_FG_FightGuideAction:ShowAdaptiveDifficulty - BattleCommon is nil")
    return
  end
  local AdaptiveDifficultySystem = BattleCommon:GetAdaptiveDifficultySystem()
  if not AdaptiveDifficultySystem then
    _SP.Logger.LogError("BW_FG_FightGuideAction:ShowAdaptiveDifficulty - AdaptiveDifficultySystem is nil")
    return
  end
  AdaptiveDifficultySystem:RequestShowChangeOffensiveAssistWindow()
end

function BW_FG_FightGuideAction:ChangeAdaptiveDifficulty(Args)
  local BattleCommon = self.System:GetOtherSubModule("BattleCommon")
  if not BattleCommon then
    _SP.Logger.LogError("BW_FG_FightGuideAction:ChangeAdaptiveDifficulty - BattleCommon is nil")
    return
  end
  local AdaptiveDifficultySystem = BattleCommon:GetAdaptiveDifficultySystem()
  if not AdaptiveDifficultySystem then
    _SP.Logger.LogError("BW_FG_FightGuideAction:ChangeAdaptiveDifficulty - AdaptiveDifficultySystem is nil")
    return
  end
  local param = math.tointeger(Args and Args[1] or 1) or 1
  _SP.Logger.LogFormat("BW_FG_FightGuideAction:ChangeAdaptiveDifficulty GuideID: %s, ActionType: %s, Param: %s", self.GuideID, self.ActionType, param)
  AdaptiveDifficultySystem:SetSystemEnabled(1 == param)
end

function BW_FG_FightGuideAction:SetCharacterDepotEnergy(Args)
  if not Args or #Args < 4 then
    _SP.Logger.LogError("BW_FG_FightGuideAction:SetCharacterDepotEnergy - Args is nil or not enough")
    return
  end
  local PawnID = math.tointeger(Args[1]) or 0
  local WeaponID = math.tointeger(Args[2]) or 0
  local DepotID = math.tointeger(Args[3]) or 0
  local Energy = tonumber(Args[4]) or 0
  _SP.Logger.LogFormat("BW_FG_FightGuideAction:SetCharacterDepotEnergy GuideID: %s, ActionType: %s, PawnID:%s, WeaponID: %s, DepotID: %s, Energy: %s", self.GuideID, self.ActionType, PawnID, WeaponID, DepotID, Energy)
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if RoleManager then
    RoleManager:SetCharacterDepotEnergy(PawnID, WeaponID, DepotID, Energy)
  end
end

function BW_FG_FightGuideAction:ChargeUltimate(Args)
  local Percent = 1
  local PawnID = 0
  if Args and #Args > 0 then
    Percent = tonumber(Args[1]) or 1
    PawnID = math.tointeger(Args[2]) or 0
  end
  _SP.Logger.LogFormat("BW_FG_FightGuideAction:ChargeUltimate GuideID: %s, ActionType: %s, Percent: %s", self.GuideID, self.ActionType, Percent)
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if RoleManager then
    if 0 == PawnID then
      RoleManager:ChargeUltimate(Percent)
    else
      RoleManager:SetCharacterUltimate(PawnID, Percent)
    end
  end
end

function BW_FG_FightGuideAction:ChargeReactor(Args)
  if not Args or 0 == #Args then
    _SP.Logger.LogError("BW_FG_FightGuideAction:ChargeReactor - Args is nil or empty")
    return
  end
  local CharacterID = math.tointeger(Args[1]) or 0
  local Percent = tonumber(Args[2]) or 1
  _SP.Logger.LogFormat("BW_FG_FightGuideAction:ChargeReactor GuideID: %s, ActionType: %s, CharacterID: %s, Percent: %s", self.GuideID, self.ActionType, CharacterID, Percent)
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if RoleManager then
    RoleManager:ChargeReactor(CharacterID, Percent)
  end
end

function BW_FG_FightGuideAction:ChargeDepot(Args)
  if nil == Args or 0 == #Args then
    _SP.Logger.LogWarning("BW_FG_FightGuideAction:ChargeDepot - Args is empty. Args: %s")
  end
  _SP.Logger.LogFormat("BW_FG_FightGuideAction:ChargeDepot GuideID: %s, ActionType: %s", self.GuideID, self.ActionType)
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if RoleManager then
    local WeaponID = math.tointeger(Args[1])
    local DepotID = math.tointeger(Args[2])
    RoleManager:ChargeDepot(WeaponID, DepotID)
  end
end

local ButtonArgName = {
  Attack = "isShowAttack",
  Weapon = "isShowStrafe",
  Ultimate = "isShowUltimate",
  Sprint = "isShowSprint",
  Aim = "isShowAim",
  Execution = "isShowExecution"
}

function BW_FG_FightGuideAction:UIStateChange(Args)
  _SP.Logger.LogFormat("BW_FG_FightGuideAction:UIStateChange GuideID: %s, ActionType: %s", self.GuideID, self.ActionType)
  local CommonUISubModule = self.System:GetOtherSubModule("CommonUISubModule")
  if not CommonUISubModule then
    _SP.Logger.LogError("BW_FG_FightGuideAction:UIStateChange - CommonUISubModule invalid")
    return
  end
  local SkillUIControl = self.System:GetOtherSubModule("UISkillButton")
  if not SkillUIControl then
    _SP.Logger.LogError("BW_FG_FightGuideAction:UIStateChange - SkillUIControl invalid")
    return
  end
  local EResetFlag = self.System:GetResetFlagDefine()
  local State = {}
  if not Args then
    _SP.Logger.LogFormat("BW_FG_FightGuideAction:UIStateChange - Show all button")
    SkillUIControl:ShowSkillButtonByState(State)
    self.System:SetResetFlag(EResetFlag.UIState, false)
    return
  end
  for _, ButtonName in pairs(Args) do
    local ArgName = ButtonArgName[ButtonName]
    if not ArgName then
      _SP.Logger.LogError("BW_FG_FightGuideAction:UIStateChange - Can't find button. ButtonName: %s", ButtonName)
    else
      State[ArgName] = 0
    end
  end
  SkillUIControl:ShowSkillButtonByState(State)
  self.System:SetResetFlag(EResetFlag.UIState, true)
end

function BW_FG_FightGuideAction:AdaptiveDifficultyDisableSwitchCharacter(Args)
  local BattleCommon = self.System:GetOtherSubModule("BattleCommon")
  if not BattleCommon then
    _SP.Logger.LogError("BW_FG_FightGuideAction:AdaptiveDifficultyDisableSwitchCharacter - BattleCommon is nil")
    return
  end
  local AdaptiveDifficultySystem = BattleCommon:GetAdaptiveDifficultySystem()
  if not AdaptiveDifficultySystem then
    _SP.Logger.LogError("BW_FG_FightGuideAction:AdaptiveDifficultyDisableSwitchCharacter - AdaptiveDifficultySystem is nil")
    return
  end
  local param = math.tointeger(Args and Args[1] or 1) or 1
  AdaptiveDifficultySystem:SetDisableOffensiveAssistSwitchCharacterAndUltimate(1 == param)
end

function BW_FG_FightGuideAction:PauseUIGuideEventListening(Args)
  if not Args or nil == Args[1] then
    _SP.Logger.LogError("BW_FG_FightGuideAction:PauseUIGuideEventListening - Args is nil or empty")
    return
  end
  local pause_flag = math.tointeger(Args[1])
  if 0 ~= pause_flag and 1 ~= pause_flag then
    _SP.Logger.LogError("BW_FG_FightGuideAction:PauseUIGuideEventListening - invalid param: %s", tostring(Args[1]))
    return
  end
  local GuideModule = self.System:GetOtherSubModule("Guide")
  if not GuideModule then
    _SP.Logger.LogError("BW_FG_FightGuideAction:PauseUIGuideEventListening - Guide module is nil")
    return
  end
  local reason = self.System:GetGuideEventListenReason()
  local EResetFlag = self.System:GetResetFlagDefine()
  if 1 == pause_flag then
    GuideModule:PauseEventListening(reason)
    self.System:SetResetFlag(EResetFlag.PauseUIGuideEventListening, true)
  else
    GuideModule:ResumeEventListening(reason)
    self.System:SetResetFlag(EResetFlag.PauseUIGuideEventListening, false)
  end
  _SP.Logger.LogFormat("BW_FG_FightGuideAction:PauseUIGuideEventListening GuideID: %s, Pause: %s", self.GuideID, tostring(1 == pause_flag))
end

return _SP.LuaClass(BW_FG_FightGuideAction)
