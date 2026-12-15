local FormulaParser = {}

local function IsFiniteNumber(Value)
  return type(Value) == "number" and Value == Value and Value ~= math.huge and Value ~= -math.huge
end

local function MakeError(Code, Position, Message)
  local Error = {
    code = Code,
    position = Position,
    message = Message
  }
  setmetatable(Error, {
    __tostring = function(Value)
      if Value.position ~= nil then
        return string.format("%s at position %d: %s", Value.code, Value.position, Value.message)
      end
      return string.format("%s: %s", Value.code, Value.message)
    end
  })
  return Error
end

local function IsDigit(Character)
  return nil ~= Character and nil ~= Character:match("%d")
end

local function IsWhitespace(Character)
  return nil ~= Character and nil ~= Character:match("%s")
end

local function AddToken(Tokens, TokenType, Value, Position)
  Tokens[#Tokens + 1] = {
    type = TokenType,
    value = Value,
    position = Position
  }
end

local function Tokenize(Expression)
  if type(Expression) ~= "string" then
    return nil, MakeError("ParseError", 1, "expression must be a string")
  end
  local Tokens = {}
  local Length = #Expression
  local Index = 1
  while Length >= Index do
    local Character = Expression:sub(Index, Index)
    if IsWhitespace(Character) then
      Index = Index + 1
    elseif IsDigit(Character) or "." == Character and IsDigit(Expression:sub(Index + 1, Index + 1)) then
      local Start = Index
      local HasDot = false
      if "." == Character then
        HasDot = true
        Index = Index + 1
      end
      while Length >= Index and IsDigit(Expression:sub(Index, Index)) do
        Index = Index + 1
      end
      if not HasDot and Expression:sub(Index, Index) == "." then
        HasDot = true
        Index = Index + 1
        while Length >= Index and IsDigit(Expression:sub(Index, Index)) do
          Index = Index + 1
        end
      end
      local RawNumber = Expression:sub(Start, Index - 1)
      local NumberValue = tonumber(RawNumber)
      if not IsFiniteNumber(NumberValue) then
        return nil, MakeError("ParseError", Start, "number is not a finite value")
      end
      AddToken(Tokens, "number", NumberValue, Start)
    elseif "$" == Character then
      local Start = Index
      Index = Index + 1
      local DigitsStart = Index
      while Length >= Index and IsDigit(Expression:sub(Index, Index)) do
        Index = Index + 1
      end
      if Index == DigitsStart then
        return nil, MakeError("ParseError", Start, "task variable must contain decimal digits after '$'")
      end
      local RawVariableID = Expression:sub(DigitsStart, Index - 1)
      local VariableID = tonumber(RawVariableID)
      if not IsFiniteNumber(VariableID) then
        return nil, MakeError("ParseError", Start, "task variable id is not a finite number")
      end
      AddToken(Tokens, "variable", VariableID, Start)
    elseif "+" == Character or "-" == Character or "*" == Character or "/" == Character then
      AddToken(Tokens, "operator", Character, Index)
      Index = Index + 1
    elseif ">" == Character or "<" == Character or "=" == Character then
      local Start = Index
      local NextCharacter = Expression:sub(Index + 1, Index + 1)
      if "=" == NextCharacter then
        AddToken(Tokens, "operator", Character .. "=", Start)
        Index = Index + 2
      else
        AddToken(Tokens, "operator", Character, Start)
        Index = Index + 1
      end
    elseif "(" == Character then
      AddToken(Tokens, "lparen", Character, Index)
      Index = Index + 1
    elseif ")" == Character then
      AddToken(Tokens, "rparen", Character, Index)
      Index = Index + 1
    else
      return nil, MakeError("ParseError", Index, string.format("unexpected character '%s'", Character))
    end
  end
  AddToken(Tokens, "eof", nil, Length + 1)
  return Tokens
end

FormulaParser.Tokenize = Tokenize
local Parser = {}
Parser.__index = Parser

function Parser.New(Tokens)
  return setmetatable({Tokens = Tokens, Index = 1}, Parser)
end

function Parser:Current()
  return self.Tokens[self.Index]
end

function Parser:Consume()
  local Token = self:Current()
  self.Index = self.Index + 1
  return Token
end

function Parser:Error(Code, Message, Position)
  local Token = self:Current()
  return nil, MakeError(Code, Position or Token.position, Message)
end

function Parser:ParsePrimary()
  local Token = self:Current()
  if Token.type == "number" then
    self:Consume()
    return {
      type = "number",
      value = Token.value,
      position = Token.position
    }
  end
  if Token.type == "variable" then
    self:Consume()
    return {
      type = "variable",
      id = Token.value,
      position = Token.position
    }
  end
  if Token.type == "lparen" then
    self:Consume()
    local Node, Error = self:ParseExpression()
    if nil == Node then
      return nil, Error
    end
    Token = self:Current()
    if Token.type ~= "rparen" then
      return self:Error("ParseError", "expected ')' to close '('")
    end
    self:Consume()
    return Node
  end
  if Token.type == "rparen" then
    return self:Error("ParseError", "unexpected ')'")
  end
  if Token.type == "eof" then
    return self:Error("ParseError", "expected number, variable, or '('")
  end
  return self:Error("ParseError", string.format("expected number, variable, or '(', got '%s'", tostring(Token.value)))
end

function Parser:ParseUnary()
  local Token = self:Current()
  if Token.type == "operator" and Token.value == "-" then
    self:Consume()
    local Operand, Error = self:ParseUnary()
    if nil == Operand then
      return nil, Error
    end
    return {
      type = "unary",
      operator = "-",
      operand = Operand,
      position = Token.position
    }
  end
  return self:ParsePrimary()
end

function Parser:ParseTerm()
  local Left, Error = self:ParseUnary()
  if nil == Left then
    return nil, Error
  end
  while true do
    local Token = self:Current()
    if Token.type ~= "operator" or Token.value ~= "*" and Token.value ~= "/" then
      break
    end
    self:Consume()
    local Right, RightError = self:ParseUnary()
    if nil == Right then
      return nil, RightError
    end
    Left = {
      type = "binary",
      operator = Token.value,
      left = Left,
      right = Right,
      position = Token.position
    }
  end
  return Left
end

function Parser:ParseExpression()
  local Left, Error = self:ParseTerm()
  if nil == Left then
    return nil, Error
  end
  while true do
    local Token = self:Current()
    if Token.type ~= "operator" or Token.value ~= "+" and Token.value ~= "-" then
      break
    end
    self:Consume()
    local Right, RightError = self:ParseTerm()
    if nil == Right then
      return nil, RightError
    end
    Left = {
      type = "binary",
      operator = Token.value,
      left = Left,
      right = Right,
      position = Token.position
    }
  end
  return Left
end

local function ParseArithmetic(Expression)
  local Tokens, TokenizeError = Tokenize(Expression)
  if nil == Tokens then
    return nil, TokenizeError
  end
  local ExpressionParser = Parser.New(Tokens)
  local AST, ParseError = ExpressionParser:ParseExpression()
  if nil == AST then
    return nil, ParseError
  end
  local Token = ExpressionParser:Current()
  if Token.type ~= "eof" then
    return nil, MakeError("ParseError", Token.position, string.format("unexpected token '%s' after expression", tostring(Token.value)))
  end
  return AST
end

FormulaParser.ParseArithmetic = ParseArithmetic

local function ResolveVariable(Node, Resolver)
  if type(Resolver) ~= "function" then
    return nil, MakeError("UnknownVariable", Node.position, "a variable resolver is required")
  end
  local Value, ResolverError = Resolver(Node.id)
  if nil ~= ResolverError then
    if type(ResolverError) == "table" and nil ~= ResolverError.code then
      return nil, ResolverError
    end
    return nil, MakeError("UnknownVariable", Node.position, tostring(ResolverError))
  end
  if not IsFiniteNumber(Value) then
    return nil, MakeError("UnknownVariable", Node.position, string.format("task variable $%s is unavailable or non-numeric", tostring(Node.id)))
  end
  return Value
end

local function EvaluateArithmeticNode(Node, Resolver)
  if type(Node) ~= "table" then
    return nil, MakeError("ParseError", nil, "invalid arithmetic AST node")
  end
  if Node.type == "number" then
    if not IsFiniteNumber(Node.value) then
      return nil, MakeError("NonFiniteResult", Node.position, "number is not finite")
    end
    return Node.value
  end
  if Node.type == "variable" then
    return ResolveVariable(Node, Resolver)
  end
  if Node.type == "unary" and Node.operator == "-" then
    local Value, Error = EvaluateArithmeticNode(Node.operand, Resolver)
    if nil == Value then
      return nil, Error
    end
    Value = -Value
    if not IsFiniteNumber(Value) then
      return nil, MakeError("NonFiniteResult", Node.position, "unary result is not finite")
    end
    return Value
  end
  if Node.type == "binary" then
    local Left, LeftError = EvaluateArithmeticNode(Node.left, Resolver)
    if nil == Left then
      return nil, LeftError
    end
    local Right, RightError = EvaluateArithmeticNode(Node.right, Resolver)
    if nil == Right then
      return nil, RightError
    end
    if Node.operator == "/" and 0 == Right then
      return nil, MakeError("DivisionByZero", Node.position, "division by zero")
    end
    local Result
    if Node.operator == "+" then
      Result = Left + Right
    elseif Node.operator == "-" then
      Result = Left - Right
    elseif Node.operator == "*" then
      Result = Left * Right
    elseif Node.operator == "/" then
      Result = Left / Right
    else
      return nil, MakeError("ParseError", Node.position, string.format("unknown arithmetic operator '%s'", tostring(Node.operator)))
    end
    if not IsFiniteNumber(Result) then
      return nil, MakeError("NonFiniteResult", Node.position, "arithmetic result is not finite")
    end
    return Result
  end
  return nil, MakeError("ParseError", Node.position, "invalid arithmetic AST node")
end

local function EvaluateArithmetic(AST, Resolver)
  return EvaluateArithmeticNode(AST, Resolver)
end

FormulaParser.EvaluateArithmetic = EvaluateArithmetic

local function ParseComparisonOperand(ExpressionParser)
  local Token = ExpressionParser:Current()
  if Token.type == "variable" then
    ExpressionParser:Consume()
    return {
      type = "variable",
      id = Token.value,
      position = Token.position
    }
  end
  if Token.type == "number" then
    ExpressionParser:Consume()
    return {
      type = "number",
      value = Token.value,
      position = Token.position
    }
  end
  if Token.type == "operator" and Token.value == "-" then
    local MinusPosition = Token.position
    ExpressionParser:Consume()
    Token = ExpressionParser:Current()
    if Token.type ~= "number" then
      return ExpressionParser:Error("InvalidComparison", "comparison numeric operand may only use '-' before a number", MinusPosition)
    end
    ExpressionParser:Consume()
    return {
      type = "number",
      value = -Token.value,
      position = MinusPosition
    }
  end
  return ExpressionParser:Error("InvalidComparison", "comparison operand must be a variable or number")
end

local function ParseComparison(Expression)
  local Tokens, TokenizeError = Tokenize(Expression)
  if nil == Tokens then
    return nil, TokenizeError
  end
  local ExpressionParser = Parser.New(Tokens)
  local Left, LeftError = ParseComparisonOperand(ExpressionParser)
  if nil == Left then
    return nil, LeftError
  end
  local OperatorToken = ExpressionParser:Current()
  local ComparisonOperators = {
    [">"] = true,
    ["<"] = true,
    [">="] = true,
    ["<="] = true,
    ["=="] = true
  }
  if OperatorToken.type ~= "operator" or not ComparisonOperators[OperatorToken.value] then
    return nil, MakeError("InvalidComparison", OperatorToken.position, "expected one comparison operator: >, <, >=, <=, ==")
  end
  ExpressionParser:Consume()
  local Right, RightError = ParseComparisonOperand(ExpressionParser)
  if nil == Right then
    return nil, RightError
  end
  local TrailingToken = ExpressionParser:Current()
  if TrailingToken.type ~= "eof" then
    return nil, MakeError("InvalidComparison", TrailingToken.position, string.format("unexpected token '%s' after comparison", tostring(TrailingToken.value)))
  end
  local VariableCount = 0
  if Left.type == "variable" then
    VariableCount = VariableCount + 1
  end
  if Right.type == "variable" then
    VariableCount = VariableCount + 1
  end
  if 0 == VariableCount then
    return nil, MakeError("InvalidComparison", OperatorToken.position, "comparison must contain at least one task variable")
  end
  return {
    type = "comparison",
    operator = OperatorToken.value,
    left = Left,
    right = Right,
    position = OperatorToken.position
  }
end

FormulaParser.ParseComparison = ParseComparison

local function EvaluateComparisonOperand(Node, Resolver)
  if type(Node) ~= "table" then
    return nil, MakeError("InvalidComparison", nil, "invalid comparison operand")
  end
  if Node.type == "number" then
    if not IsFiniteNumber(Node.value) then
      return nil, MakeError("NonFiniteResult", Node.position, "comparison number is not finite")
    end
    return Node.value
  end
  if Node.type == "variable" then
    return ResolveVariable(Node, Resolver)
  end
  return nil, MakeError("InvalidComparison", Node.position, "invalid comparison operand")
end

local function EvaluateComparison(AST, Resolver)
  if type(AST) ~= "table" or AST.type ~= "comparison" then
    return nil, MakeError("InvalidComparison", nil, "invalid comparison AST")
  end
  local Left, LeftError = EvaluateComparisonOperand(AST.left, Resolver)
  if nil == Left then
    return nil, LeftError
  end
  local Right, RightError = EvaluateComparisonOperand(AST.right, Resolver)
  if nil == Right then
    return nil, RightError
  end
  if AST.operator == ">" then
    return Left > Right
  elseif AST.operator == "<" then
    return Left < Right
  elseif AST.operator == ">=" then
    return Left >= Right
  elseif AST.operator == "<=" then
    return Left <= Right
  elseif AST.operator == "==" then
    return Left == Right
  end
  return nil, MakeError("InvalidComparison", AST.position, string.format("unknown comparison operator '%s'", tostring(AST.operator)))
end

FormulaParser.EvaluateComparison = EvaluateComparison
return FormulaParser
