local FormulaParser = require("Module/CommonSubModule/SubModule_TaskSystem/Util/TaskFormulaParser")
local Test = {}

local function Log(Message, IsError)
  if _SP ~= nil and nil ~= _SP.Logger then
    if IsError then
      _SP.Logger.LogError(Message)
    else
      _SP.Logger.Log(Message)
    end
  elseif nil ~= print then
    print(Message)
  end
end

local function NearlyEqual(Actual, Expected)
  return type(Actual) == "number" and type(Expected) == "number" and math.abs(Actual - Expected) < 1.0E-6
end

local function Run()
  local Variables = {
    [1001] = 2,
    [1002] = 3.5,
    [1003] = -4
  }
  
  local function ResolveVariable(VariableID)
    local Value = Variables[VariableID]
    if nil == Value then
      return nil, string.format("task variable $%s is unavailable", tostring(VariableID))
    end
    return Value
  end
  
  local Total = 0
  local Passed = 0
  local Failures = {}
  
  local function Check(Name, Condition, Detail)
    Total = Total + 1
    if Condition then
      Passed = Passed + 1
      Log(string.format("[TaskFormulaParserTest] PASS %s", Name))
    else
      local Message = string.format("[TaskFormulaParserTest] FAIL %s%s", Name, Detail and ": " .. Detail or "")
      Failures[#Failures + 1] = Message
      Log(Message, true)
    end
  end
  
  local function CheckArithmetic(Name, Expression, Expected)
    local AST, ParseError = FormulaParser.ParseArithmetic(Expression)
    Check(Name .. " parses", nil ~= AST, ParseError and tostring(ParseError) or nil)
    if nil == AST then
      return
    end
    local Actual, EvaluateError = FormulaParser.EvaluateArithmetic(AST, ResolveVariable)
    Check(Name .. " evaluates", nil == EvaluateError and NearlyEqual(Actual, Expected), EvaluateError and tostring(EvaluateError) or string.format("expected %s, got %s", tostring(Expected), tostring(Actual)))
  end
  
  local function CheckArithmeticError(Name, Expression, ExpectedCode)
    local AST, ParseError = FormulaParser.ParseArithmetic(Expression)
    if nil == AST then
      Check(Name, nil ~= ParseError and ParseError.code == ExpectedCode, ParseError and tostring(ParseError) or "missing parse error")
      return
    end
    local _, EvaluateError = FormulaParser.EvaluateArithmetic(AST, ResolveVariable)
    Check(Name, nil ~= EvaluateError and EvaluateError.code == ExpectedCode, EvaluateError and tostring(EvaluateError) or "missing evaluation error")
  end
  
  local function CheckComparison(Name, Expression, Expected)
    local AST, ParseError = FormulaParser.ParseComparison(Expression)
    Check(Name .. " parses", nil ~= AST, ParseError and tostring(ParseError) or nil)
    if nil == AST then
      return
    end
    local Actual, EvaluateError = FormulaParser.EvaluateComparison(AST, ResolveVariable)
    Check(Name .. " evaluates", nil == EvaluateError and Actual == Expected, EvaluateError and tostring(EvaluateError) or string.format("expected %s, got %s", tostring(Expected), tostring(Actual)))
  end
  
  local function CheckComparisonError(Name, Expression, ExpectedCode)
    local AST, ParseError = FormulaParser.ParseComparison(Expression)
    Check(Name, nil == AST and nil ~= ParseError and ParseError.code == ExpectedCode, ParseError and tostring(ParseError) or "comparison unexpectedly parsed")
  end
  
  CheckArithmetic("multi-variable precedence", "$1001 + $1002 * 2", 9)
  CheckArithmetic("parentheses", "($1001 + $1002) * 2", 11)
  CheckArithmetic("decimal intermediate", "10 / 4 + .5", 3)
  CheckArithmetic("unary minus", "-$1001 + 4.5", 2.5)
  CheckArithmetic("nested unary minus", "-$1001 * -2", 4)
  CheckArithmetic("all arithmetic operators", "$1001 + $1002 - 1 * 2 / 4", 5)
  local AST = FormulaParser.ParseArithmetic("$1001 + $1002 * 2")
  Check("AST root is addition", nil ~= AST and AST.type == "binary" and AST.operator == "+")
  Check("AST multiplication is right child", nil ~= AST and nil ~= AST.right and "binary" == AST.right.type and AST.right.operator == "*")
  CheckComparison("variable less-than variable", "$1001 < $1002", true)
  CheckComparison("variable greater-than-or-equal constant", "$1002 >= 3.5", true)
  CheckComparison("variable equal negative constant", "$1003 == -4", true)
  CheckComparison("variable unequal variable", "$1001 == $1003", false)
  CheckComparison("variable less-than constant", "$1001 < 1", false)
  CheckArithmeticError("unknown variable", "$9999 + 1", "UnknownVariable")
  CheckArithmeticError("division by zero", "$1001 / 0", "DivisionByZero")
  CheckArithmeticError("invalid character", "$1001 + foo", "ParseError")
  CheckArithmeticError("trailing operator", "$1001 +", "ParseError")
  CheckArithmeticError("missing closing parenthesis", "($1001 + 1", "ParseError")
  CheckArithmeticError("trailing token", "$1001 2", "ParseError")
  CheckArithmeticError("multiple decimal points", "1.2.3", "ParseError")
  CheckComparisonError("constant-only comparison", "1 < 2", "InvalidComparison")
  CheckComparisonError("arithmetic comparison operand", "$1001 + 1 > 2", "InvalidComparison")
  CheckComparisonError("comparison trailing token", "$1001 > 1 < 2", "InvalidComparison")
  local Summary = string.format("[TaskFormulaParserTest] %d/%d passed", Passed, Total)
  if 0 == #Failures then
    Log(Summary)
  else
    Log(Summary, true)
  end
  return 0 == #Failures, {
    total = Total,
    passed = Passed,
    failures = Failures
  }
end

Test.Run = Run
return Test
