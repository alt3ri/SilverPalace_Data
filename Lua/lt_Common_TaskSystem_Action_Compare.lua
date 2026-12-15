local lt_Common_TaskSystem_Action_Compare = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")
local FormulaParser = require("Module/CommonSubModule/SubModule_TaskSystem/Util/TaskFormulaParser")

local function IsFiniteNumber(Value)
  return type(Value) == "number" and Value == Value and Value ~= math.huge and Value ~= -math.huge
end

local function IsValidVarID(Value)
  return IsFiniteNumber(Value) and 0 == Value % 1 and Value > 0
end

function lt_Common_TaskSystem_Action_Compare:OnConstruct_CallFromBase(ActionConfig)
  self.Expression = nil
  self.AST = nil
  self.EvaluateError = nil
  self.ConfigValid = false
  self.ActionEnded = false
  self.TickRegistered = false
  if type(ActionConfig) ~= "table" then
    self:LevelActionLogWarn("LA - Compare InvalidConfig: compare action has no ActionConfig")
    return
  end
  local Expression = ActionConfig.client_param1
  if type(Expression) ~= "string" or Expression:match("^%s*$") then
    self:LevelActionLogWarn("LA - Compare InvalidConfig: compare expression is empty")
    return
  end
  local AST, ParseError = FormulaParser.ParseComparison(Expression)
  if nil == AST then
    self:LevelActionLogWarn("LA - Compare expression parse failed: %s", tostring(ParseError))
    return
  end
  self.TaskLocalVarSystem = self.ParentSystem:GetSubModuleOtherSystem("TaskLocalVar")
  if nil == self.TaskLocalVarSystem then
    self:LevelActionLogWarn("LA - Compare TaskLocalVarSystem")
    return
  end
  self.Expression = Expression
  self.AST = AST
  self.ConfigValid = true
end

function lt_Common_TaskSystem_Action_Compare:ResolveVariable(VarID)
  if not IsValidVarID(VarID) then
    return nil, "LA - Compare ValidVarID Error"
  end
  local Value = self.TaskLocalVarSystem:GetTaskLocalVar(self.ParentAction.TaskType, self.ParentAction.ParentTaskID, VarID)
  if not IsFiniteNumber(Value) then
    return nil, "LA - Compare IsFiniteNumber"
  end
  return Value
end

function lt_Common_TaskSystem_Action_Compare:EvaluateCondition()
  return FormulaParser.EvaluateComparison(self.AST, function(VarID)
    return self:ResolveVariable(VarID)
  end)
end

function lt_Common_TaskSystem_Action_Compare:EndAction()
  if self.ActionEnded then
    return
  end
  self.ActionEnded = true
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_Compare:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base(...)
end

function lt_Common_TaskSystem_Action_Compare:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base(...)
end

function lt_Common_TaskSystem_Action_Compare:StartAction_CallFromBase(...)
  if self.ActionEnded or self.TickRegistered then
    return
  end
  if not self.ConfigValid then
    self:EndAction()
    return
  end
  local Result, EvaluateError = self:EvaluateCondition()
  self.EvaluateError = EvaluateError
  if nil == Result then
    self:LevelActionLogWarn("Compare expression evaluate failed: %s", tostring(EvaluateError))
    self:EndAction()
    return
  end
  if Result then
    self:EndAction()
    return
  end
  self.ParentSystem.TickManager:RegisterTickObject(self)
  self.TickRegistered = true
end

function lt_Common_TaskSystem_Action_Compare:OnCoreTick(DeltaTime)
  if self.ActionEnded then
    return
  end
  local Result, EvaluateError = self:EvaluateCondition()
  self.EvaluateError = EvaluateError
  if nil == Result then
    self:LevelActionLogWarn("Compare expression evaluate failed during Tick: %s", tostring(EvaluateError))
    self:EndAction()
    return
  end
  if Result then
    self:EndAction()
  end
end

function lt_Common_TaskSystem_Action_Compare:OnActionEnd_CallFromBase(...)
  self.TickRegistered = false
  self.EvaluateError = nil
end

return lt_Common_TaskSystem_Action_Compare
