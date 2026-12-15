local lt_Common_TaskSystem_Action_Arithmetic = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")
local FormulaParser = require("Module/CommonSubModule/SubModule_TaskSystem/Util/TaskFormulaParser")
local INT64_MIN = -9.223372036854776E18
local INT64_MAX_EXCLUSIVE = 9.223372036854776E18

local function IsFiniteNumber(Value)
  return type(Value) == "number" and Value == Value and Value ~= math.huge and Value ~= -math.huge
end

local function IsInteger(Value)
  return IsFiniteNumber(Value) and 0 == Value % 1
end

local function IsValidTargetVarID(Value)
  return IsInteger(Value) and Value > 0
end

local function ParseTargetVarID(Value)
  if type(Value) == "string" and Value:match("^%s*%d+%s*$") == nil then
    return nil
  end
  local TargetVarID = tonumber(Value)
  if not IsValidTargetVarID(TargetVarID) then
    return nil
  end
  return TargetVarID
end

local function IsValidInt64(Value)
  return IsInteger(Value) and Value >= INT64_MIN and Value < INT64_MAX_EXCLUSIVE
end

function lt_Common_TaskSystem_Action_Arithmetic:OnConstruct_CallFromBase(ActionConfig)
  self.TargetVarID = nil
  self.Expression = nil
  self.Persist = false
  self.AST = nil
  self.Result = nil
  self.EvaluateError = nil
  self.ConfigValid = false
  self.ActionEnded = false
  if type(ActionConfig) ~= "table" then
    self:LevelActionLogWarn("LA - Arithmetic InvalidConfig: arithmetic action has no ActionConfig")
    return
  end
  local TargetVarID = ParseTargetVarID(ActionConfig.client_param1)
  if nil == TargetVarID then
    self:LevelActionLogWarn("LA - Arithmetic InvalidTargetVariable: target variable must be one positive integer: %s", tostring(ActionConfig.client_param1))
    return
  end
  local Expression = ActionConfig.client_param2
  if type(Expression) ~= "string" or Expression:match("^%s*$") then
    self:LevelActionLogWarn("LA - Arithmetic InvalidConfig: arithmetic expression is empty")
    return
  end
  local PersistValue = ActionConfig.client_param3 or 0
  self.TaskLocalVarSystem = self.ParentSystem:GetSubModuleOtherSystem("TaskLocalVar")
  if nil == self.TaskLocalVarSystem then
    self:LevelActionLogWarn("LA - Arithmetic TaskLocalVarSystem")
    return
  end
  local AST, ParseError = FormulaParser.ParseArithmetic(Expression)
  if nil == AST then
    self:LevelActionLogWarn("LA - Arithmetic expression parse failed: %s", tostring(ParseError))
    return
  end
  self.TargetVarID = TargetVarID
  self.Expression = Expression
  self.Persist = 1 == tonumber(PersistValue)
  self.AST = AST
  self.ConfigValid = true
end

function lt_Common_TaskSystem_Action_Arithmetic:ResolveVariable(VarID)
  if not IsValidTargetVarID(VarID) then
    return nil, "LA - Arithmetic IsValidTargetVarID"
  end
  if self.TaskLocalVarSystem == nil then
    return nil, "LA - Arithmetic IsValid TaskLocalVarSystem"
  end
  local Value = self.TaskLocalVarSystem:GetTaskLocalVar(self.ParentAction.TaskType, self.ParentAction.ParentTaskID, VarID)
  if not IsFiniteNumber(Value) then
    return nil, "LA - Arithmetic IsFiniteNumber"
  end
  return Value
end

function lt_Common_TaskSystem_Action_Arithmetic:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base(...)
end

function lt_Common_TaskSystem_Action_Arithmetic:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base(...)
end

function lt_Common_TaskSystem_Action_Arithmetic:StartAction_CallFromBase(...)
  if self.ActionEnded then
    return
  end
  if not self.ConfigValid then
    self:EndAction()
    return
  end
  local Result, EvaluateError = FormulaParser.EvaluateArithmetic(self.AST, function(VarID)
    return self:ResolveVariable(VarID)
  end)
  self.Result = Result
  self.EvaluateError = EvaluateError
  if nil == Result then
    self:LevelActionLogWarn("LA - Arithmetic expression evaluate failed: %s", tostring(EvaluateError))
    self:EndAction()
    return
  end
  if not IsFiniteNumber(Result) then
    self:LevelActionLogWarn("LA - Arithmetic NonFiniteResult: arithmetic result is not finite: %s", tostring(Result))
    self:EndAction()
    return
  end
  if not IsValidInt64(Result) then
    self:LevelActionLogWarn("LA - Arithmetic NonIntegerResult: arithmetic result must be an int64 integer: %s", tostring(Result))
    self:EndAction()
    return
  end
  if nil == self.TaskLocalVarSystem then
    self:LevelActionLogWarn("LA - Arithmetic UpdateRejected: TaskLocalVar system is nil")
    self:EndAction()
    return
  end
  local RequestResult = self.TaskLocalVarSystem:Req_TaskLocalVarUpdate(self.ParentAction.TaskType, self.ParentAction.ParentTaskID, self.TargetVarID, Result, self.Persist)
  if false == RequestResult then
    self:LevelActionLogWarn("LA - Arithmetic UpdateRejected: arithmetic variable update was rejected")
  end
  self:EndAction()
end

function lt_Common_TaskSystem_Action_Arithmetic:EndAction()
  if self.ActionEnded then
    return
  end
  self.ActionEnded = true
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_Arithmetic:OnActionEnd_CallFromBase(...)
  self.Result = nil
  self.EvaluateError = nil
end

return lt_Common_TaskSystem_Action_Arithmetic
