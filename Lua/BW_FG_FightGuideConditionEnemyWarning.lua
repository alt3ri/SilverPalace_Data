local BW_FG_FightGuideConditionEnemyWarning = _SP.MakeClass("Util/RichTextUtil/BW_FG_FightGuideConditionBase")

function BW_FG_FightGuideConditionEnemyWarning:OnChildConstruct(FightGuideSystem, GuideID, ConditionType)
  self.FastCoreTickHandle = nil
end

function BW_FG_FightGuideConditionEnemyWarning:OnCondition(Args)
  if not Args or 0 == #Args then
    _SP.Logger.LogError("BW_FG_FightGuideConditionEnemyWarning:OnCondition - Args is nil or empty")
    self:Trigger()
    return
  end
  self.WarningTypeStr = Args[1]
  _SP.Logger.Log("BW_FG_FightGuideConditionEnemyWarning:OnCondition WarningTypeStr: ", self.WarningTypeStr)
  self.BattleMonsterModule = _SP.ModuleManager:GetSubModule("BattleMonsterSubModule")
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function BW_FG_FightGuideConditionEnemyWarning:OnUnInit()
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
end

function BW_FG_FightGuideConditionEnemyWarning:OnFastCoreTick()
  if self.BattleMonsterModule ~= nil then
    if self.WarningTypeStr == "B" then
      if self.BattleMonsterModule:GetIsWarningBlue(2) then
        _SP.Logger.Log("BW_FG_FightGuideConditionEnemyWarning:OnFastCoreTick - Warning Blue Triggered")
        self:Trigger()
      end
    elseif self.WarningTypeStr == "Y" then
      if self.BattleMonsterModule:GetIsWarningYellow(2) then
        _SP.Logger.Log("BW_FG_FightGuideConditionEnemyWarning:OnFastCoreTick - Warning Yellow Triggered")
        self:Trigger()
      end
    elseif self.WarningTypeStr == "R" and self.BattleMonsterModule:GetIsWarningRed(2) then
      _SP.Logger.Log("BW_FG_FightGuideConditionEnemyWarning:OnFastCoreTick - Warning Red Triggered")
      self:Trigger()
    end
  end
end

return _SP.LuaClass(BW_FG_FightGuideConditionEnemyWarning)
