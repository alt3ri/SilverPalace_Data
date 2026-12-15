local BW_FG_FightGuideConditionPlayerUltimateReady = _SP.MakeClass("Util/RichTextUtil/BW_FG_FightGuideConditionBase")

function BW_FG_FightGuideConditionPlayerUltimateReady:OnChildConstruct(FightGuideSystem, GuideID, ConditionType)
  self.FastCoreTickHandle = nil
end

function BW_FG_FightGuideConditionPlayerUltimateReady:OnCondition(Args)
  _SP.Logger.Log("BW_FG_FightGuideConditionPlayerUltimateReady:OnCondition")
  self.RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function BW_FG_FightGuideConditionPlayerUltimateReady:OnUnInit()
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
end

function BW_FG_FightGuideConditionPlayerUltimateReady:OnFastCoreTick()
  if self.RoleManager ~= nil and self.RoleManager:IsUltimateFullyCharged() then
    self:Trigger()
  end
end

return _SP.LuaClass(BW_FG_FightGuideConditionPlayerUltimateReady)
