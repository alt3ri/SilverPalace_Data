local s_CSM_GDUI_ZombieWaveFightUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GDUI_ZombieWaveFightUI:OnConstruct(waitingList)
  self:InitFightData()
end

function s_CSM_GDUI_ZombieWaveFightUI:InitFightData()
  self.bNeedPlayAnimStart = true
  self.CurDungeonId = 0
  self.CurBattleID = 0
  self.FightKillCount = 0
  self.FightKillStar = 0
  self.HighestKillCount = 0
end

function s_CSM_GDUI_ZombieWaveFightUI:OnInitialize(waitingList)
  self.FightTaskHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.ZombieWaveFightTask)
  if self.FightTaskHandle then
    self.FightTaskHandle:RegisterOnSystemFunctionActive(self, self.OnFightTaskActive)
    self.FightTaskHandle:RegisterOnSystemFunctionDeActive(self, self.OnFightTaskDeActive)
  end
  self.FightKillHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.ZombieWaveFightKill)
  if self.FightKillHandle then
    self.FightKillHandle:RegisterOnSystemFunctionActive(self, self.OnFightKillActive)
    self.FightKillHandle:RegisterOnSystemFunctionDeActive(self, self.OnFightKillDeActive)
  end
  self.RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  if self.RepeatableDungeonSystemModule then
    self.OnDungeonBattleStartHandle = self.RepeatableDungeonSystemModule:RegisterDungeonBattleStart(self, self.OnDungeonBattleStart)
    self.OnDungeonBattleEndHandle = self.RepeatableDungeonSystemModule:RegisterDungeonBattleEnd(self, self.OnDungeonBattleEnd)
    self.OnKillCountChangeHandle = self.RepeatableDungeonSystemModule:RegisterZombieWaveKillCountChange(self, self.OnKillCountChange)
  end
end

function s_CSM_GDUI_ZombieWaveFightUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_GDUI_ZombieWaveFightUI:OnActive()
  self:InitTraceInfoController()
end

function s_CSM_GDUI_ZombieWaveFightUI:OnClear(waitingList)
  self:UnInitTraceInfoController()
end

function s_CSM_GDUI_ZombieWaveFightUI:OnUnInitialize()
  if self.RepeatableDungeonSystemModule then
    if self.OnDungeonBattleStartHandle then
      self.RepeatableDungeonSystemModule:UnregisterDungeonBattleStart(self.OnDungeonBattleStartHandle)
      self.OnDungeonBattleStartHandle = nil
    end
    if self.OnDungeonBattleEndHandle then
      self.RepeatableDungeonSystemModule:UnregisterDungeonBattleEnd(self.OnDungeonBattleEndHandle)
      self.OnDungeonBattleEndHandle = nil
    end
  end
  if self.OnKillCountChangeHandle then
    self.RepeatableDungeonSystemModule:UnregisterZombieWaveKillCountChange(self.OnKillCountChangeHandle)
  end
  if self.FightTaskHandle then
    self.FightTaskHandle:UnRegisterOnSystemFunctionActive()
    self.FightTaskHandle:UnRegisterOnSystemFunctionDeActive()
  end
  if self.FightKillHandle then
    self.FightKillHandle:UnRegisterOnSystemFunctionActive()
    self.FightKillHandle:UnRegisterOnSystemFunctionDeActive()
  end
end

function s_CSM_GDUI_ZombieWaveFightUI:OnDungeonBattleStart(BattleID)
  _SP.Logger.Log("c_UMG_Horde_HUDIntegralLeft:OnDungeonBattleStart")
  self:SetCurBattleID(BattleID)
end

function s_CSM_GDUI_ZombieWaveFightUI:OnDungeonBattleEnd()
  _SP.Logger.Log("c_UMG_Horde_HUDIntegralLeft:OnDungeonBattleEnd")
end

function s_CSM_GDUI_ZombieWaveFightUI:OnFightTaskActive(Params)
end

function s_CSM_GDUI_ZombieWaveFightUI:OnFightTaskDeActive(Params)
end

function s_CSM_GDUI_ZombieWaveFightUI:OnFightKillActive(Params)
  local ParamsVars = Params.ActiveParams.active_reason
  self.CurDungeonId = ParamsVars[1]
  if self.CurDungeonId then
    self:InitData()
  else
    _SP.Logger.LogError("s_CSM_GDUI_ZombieWaveFightUI:OnSystemFuncActive CurDungeonId is nil")
  end
  self.ParentSubModule:OpenWidget("UMG_FightUI_Top")
end

function s_CSM_GDUI_ZombieWaveFightUI:OnFightKillDeActive(Params)
  self.ParentSubModule:CloseWidget("UMG_FightUI_Top")
end

function s_CSM_GDUI_ZombieWaveFightUI:InitData()
  local Annu
  self.HighestKillCount, Annu = self.RepeatableDungeonSystemModule:GetZombieWaveKillCountAndStarAward(self.CurDungeonId)
end

function s_CSM_GDUI_ZombieWaveFightUI:SetCurBattleID(CurBattleID)
  if not CurBattleID then
    self.CurBattleID = self.CurBattleID or 0
  else
    self.CurBattleID = CurBattleID
  end
end

function s_CSM_GDUI_ZombieWaveFightUI:OnKillCountChange(DungeonID, KillCount, StarAward)
  if self.CurDungeonId ~= DungeonID then
    return
  end
  self.FightKillCount = KillCount
  self.FightKillStar = StarAward
end

function s_CSM_GDUI_ZombieWaveFightUI:GetOnShowInfo()
  return self.bNeedPlayAnimStart
end

function s_CSM_GDUI_ZombieWaveFightUI:GetFightKillCountAndIsNew(KillCount)
  if KillCount then
    return KillCount, KillCount > self.HighestKillCount, self.FightKillStar
  end
  return false, false
end

function s_CSM_GDUI_ZombieWaveFightUI:GetCurDungeonId()
  return self.CurDungeonId
end

function s_CSM_GDUI_ZombieWaveFightUI:SetbNeedPlayAnimStart(isTrue)
  self.bNeedPlayAnimStart = isTrue
end

function s_CSM_GDUI_ZombieWaveFightUI:InitTraceInfoController()
  local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if CommonUISubModule then
    self.TraceInfoController = CommonUISubModule:GetTraceInfoController("ZombieWaveFightUI")
    self.TraceInfoController:SetIconName("Fight")
    self.TraceInfoController:SetTextByTransID(1930500001)
    self.TraceInfoController:Activate()
  end
end

function s_CSM_GDUI_ZombieWaveFightUI:UnInitTraceInfoController()
  if self.TraceInfoController then
    self.TraceInfoController:DeActivate()
    self.TraceInfoController:Release()
    self.TraceInfoController = nil
  end
end

return s_CSM_GDUI_ZombieWaveFightUI
