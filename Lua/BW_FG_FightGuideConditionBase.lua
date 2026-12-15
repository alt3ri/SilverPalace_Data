local BW_FG_FightGuideConditionBase = {}

function BW_FG_FightGuideConditionBase:OnConstruct(FightGuideSystem, GuideID, ConditionType)
  self.System = FightGuideSystem
  self.GuideID = GuideID
  self.ConditionType = ConditionType
  self.bTriggered = false
  self.OnTriggerDelegate = _SP.DeclarationUtil.LuaDelegate()
  self:OnChildConstruct(FightGuideSystem, GuideID, ConditionType)
end

function BW_FG_FightGuideConditionBase:UnInit()
  self:OnUnInit()
  self.System = nil
  self.OnTriggerDelegate:UnBind()
  self.OnTriggerDelegate = nil
  self.GuideID = nil
  self.ConditionType = nil
  self.bTriggered = false
end

function BW_FG_FightGuideConditionBase:RegisterDelegate(LuaObject, Callback, ...)
  self.OnTriggerDelegate:Bind(LuaObject, Callback, ...)
end

function BW_FG_FightGuideConditionBase:Trigger()
  if self.bTriggered then
    return
  end
  self.bTriggered = true
  self.OnTriggerDelegate:ExecuteIfBind()
end

function BW_FG_FightGuideConditionBase:Pause()
end

function BW_FG_FightGuideConditionBase:Resume()
end

function BW_FG_FightGuideConditionBase:OnChildConstruct(FightGuideSystem, GuideID, ConditionType)
  _SP.Logger.LogError("BW_FG_FightGuideConditionBase:OnChildConstruct - ConditionType: %s is not implemented", ConditionType)
end

function BW_FG_FightGuideConditionBase:OnCondition(Args)
  _SP.Logger.LogError("BW_FG_FightGuideConditionBase:OnCondition - ConditionType: %s is not implemented", self.ConditionType)
end

function BW_FG_FightGuideConditionBase:OnUnInit()
  _SP.Logger.LogError("BW_FG_FightGuideConditionBase:OnUnInit - ConditionType: %s is not implemented", self.ConditionType)
end

return _SP.LuaClass(BW_FG_FightGuideConditionBase)
