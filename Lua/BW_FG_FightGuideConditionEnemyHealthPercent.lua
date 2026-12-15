local BW_FG_FightGuideConditionEnemyHealthPercent = _SP.MakeClass("Util/RichTextUtil/BW_FG_FightGuideConditionBase")

function BW_FG_FightGuideConditionEnemyHealthPercent:OnChildConstruct(FightGuideSystem, GuideID, ConditionType)
  self.FastCoreTickHandle = nil
end

function BW_FG_FightGuideConditionEnemyHealthPercent:OnCondition(Args)
  if not Args or #Args < 3 then
    _SP.Logger.LogError("BW_FG_FightGuideConditionEnemyHealthPercent:OnCondition - Args is nil or less than 3")
    self:Trigger()
    return
  end
  self.MonsterInstID = math.tointeger(Args[1]) or 0
  self.Percent = tonumber(Args[2]) or 1
  self.CompareStrategy = Args[3]
  _SP.Logger.Log("BW_FG_FightGuideConditionEnemyHealthPercent:OnCondition MonsterInstID:", self.MonsterInstID, "Percent:", self.Percent, "Strategy:", self.CompareStrategy)
  self.RoleManagerSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function BW_FG_FightGuideConditionEnemyHealthPercent:OnUnInit()
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
end

function BW_FG_FightGuideConditionEnemyHealthPercent:OnFastCoreTick()
  if self.RoleManagerSystem ~= nil then
    local Percent = self.RoleManagerSystem:GetMonsterHealthPercent(self.MonsterInstID)
    if self.CompareStrategy == "GTE" then
      if Percent >= self.Percent then
        self:Trigger()
      end
    elseif self.CompareStrategy == "LTE" then
      if Percent <= self.Percent then
        self:Trigger()
      end
    else
      _SP.Logger.LogWarning("BW_FG_FightGuideConditionEnemyHealthPercent:OnFastCoreTick - Unknown CompareStrategy:", self.CompareStrategy)
      self:Trigger()
    end
  end
end

return _SP.LuaClass(BW_FG_FightGuideConditionEnemyHealthPercent)
