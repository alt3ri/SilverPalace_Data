local s_CSM_A_ExpressionParser = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local precedence = {
  ["@"] = 1,
  ["+"] = 2,
  ["-"] = 2,
  ["*"] = 3,
  ["/"] = 3,
  [">"] = 0,
  ["<"] = 0,
  ["="] = 0,
  [">="] = 0,
  ["<="] = 0,
  ["=="] = 0,
  ["!="] = 0,
  ["&"] = -1,
  ["|"] = -1,
  ["u-"] = 4,
  ["!"] = 5
}
setmetatable(precedence, {
  __index = function(table, key)
    return table["@"]
  end
})

function precedence:__index(key)
  return -1
end

local associative = {
  ["@"] = "L",
  ["+"] = "L",
  ["-"] = "L",
  ["*"] = "L",
  ["/"] = "L",
  [">"] = "L",
  ["<"] = "L",
  ["&"] = "L",
  ["|"] = "L",
  ["="] = "L",
  [">="] = "L",
  ["<="] = "L",
  ["=="] = "L",
  ["!="] = "L",
  ["u-"] = "R",
  ["!"] = "R"
}

local function fetchToken(expressionStr, currentIndex)
  local char = expressionStr:sub(currentIndex, currentIndex)
  local token = ""
  local tokenType
  if char:match("%d") or "." == char and expressionStr:sub(currentIndex + 1, currentIndex + 1):match("%d") or "@" == char and expressionStr:sub(currentIndex + 1, currentIndex + 1):match("%d") then
    tokenType = "number"
    if "." == char then
      token = "0" .. char
    elseif "@" == char then
      tokenType = "actionParam"
    else
      token = char
    end
    currentIndex = currentIndex + 1
    local foundDot = "." == char
    while currentIndex <= #expressionStr do
      local nextChar = expressionStr:sub(currentIndex, currentIndex)
      if nextChar:match("%[") then
        tokenType = "action"
        break
      elseif nextChar:match("%d") then
        token = token .. nextChar
        currentIndex = currentIndex + 1
      elseif "." == nextChar and not foundDot then
        token = token .. nextChar
        foundDot = true
        currentIndex = currentIndex + 1
      elseif "," ~= nextChar and nextChar:match("_") then
        tokenType = "variable"
        token = token .. nextChar
        currentIndex = currentIndex + 1
      else
        break
      end
    end
    currentIndex = currentIndex - 1
  elseif expressionStr:sub(currentIndex, currentIndex + 4) == "floor" then
    token = "floor"
    tokenType = "action"
    currentIndex = currentIndex + 4
  elseif expressionStr:sub(currentIndex, currentIndex + 4) == "round" then
    token = "round"
    tokenType = "action"
    currentIndex = currentIndex + 4
  elseif expressionStr:sub(currentIndex, currentIndex + 3) == "ceil" then
    token = "ceil"
    tokenType = "action"
    currentIndex = currentIndex + 3
  elseif expressionStr:sub(currentIndex, currentIndex + 2) == "max" then
    token = "max"
    tokenType = "action"
    currentIndex = currentIndex + 2
  elseif expressionStr:sub(currentIndex, currentIndex + 2) == "min" then
    token = "min"
    tokenType = "action"
    currentIndex = currentIndex + 2
  elseif char:match("%a") then
    token = char
    tokenType = "variable"
    currentIndex = currentIndex + 1
    while currentIndex <= #expressionStr and expressionStr:sub(currentIndex, currentIndex):match("[%w_]") do
      token = token .. expressionStr:sub(currentIndex, currentIndex)
      currentIndex = currentIndex + 1
    end
    currentIndex = currentIndex - 1
  elseif char:match("[%+%-*/<>=|&!]") then
    token = char
    tokenType = "operator"
    local nextChar = expressionStr:sub(currentIndex + 1, currentIndex + 1)
    if (">" == char or "<" == char or "=" == char or "!" == char) and "=" == nextChar then
      token = token .. "="
      currentIndex = currentIndex + 1
    elseif "&" == char and "&" == nextChar or "|" == char and "|" == nextChar then
      currentIndex = currentIndex + 1
    end
  elseif "," == char then
    token = ","
    tokenType = "separator"
  elseif "(" == char or ")" == char or "[" == char or "]" == char then
    token = char
    tokenType = "parenthesis"
  end
  return token, tokenType, currentIndex
end

local function isUnaryContext(prevType, prevTok)
  if nil == prevType then
    return true
  end
  if "(" == prevTok or "[" == prevTok then
    return true
  end
  if "operator" == prevType then
    return true
  end
  if "separator" == prevType then
    return true
  end
  return false
end

local function convertToPostfix(expressionStr)
  local stack, output = {}, {}
  local index = 1
  local token, tokenType, prevToken, prevTokenType
  local arityStack = {}
  
  local function shouldInsertAbsent(curTok, curType, prevTok, prevType)
    if "]" == curTok and "[" == prevTok then
      return false
    end
    if ("," == curTok or "]" == curTok) and ("[" == prevTok or "," == prevTok) then
      return true
    end
    return false
  end
  
  while index <= #expressionStr do
    token, tokenType, index = fetchToken(expressionStr, index)
    if shouldInsertAbsent(token, tokenType, prevToken, prevTokenType) then
      table.insert(output, "__ABSENT__")
    end
    if "action" == tokenType then
      table.insert(stack, "@" .. token)
    elseif "number" == tokenType or "variable" == tokenType then
      table.insert(output, token)
    elseif "actionParam" == tokenType then
      table.insert(output, "@" .. token)
    elseif "separator" == tokenType then
      while #stack > 0 and "(" ~= stack[#stack] and "[" ~= stack[#stack] do
        table.insert(output, table.remove(stack))
      end
      if #arityStack > 0 then
        arityStack[#arityStack] = arityStack[#arityStack] + 1
      end
    elseif "operator" == tokenType then
      local op = token
      if "-" == token and isUnaryContext(prevTokenType, prevToken) then
        op = "u-"
      elseif "!" == token then
        if not isUnaryContext(prevTokenType, prevToken) then
          _SP.Logger.LogWarn("ExpressionParser: '!' in non-unary context near: " .. tostring(prevToken or "BOF"))
        end
        op = "!"
      end
      while #stack > 0 and "(" ~= stack[#stack] and "[" ~= stack[#stack] and (precedence[stack[#stack]] > precedence[op] or precedence[stack[#stack]] == precedence[op] and "L" == associative[op]) do
        table.insert(output, table.remove(stack))
      end
      table.insert(stack, op)
    elseif "(" == token or "[" == token then
      table.insert(stack, token)
      if "[" == token then
        table.insert(arityStack, 0)
      elseif "(" == token and #stack >= 2 then
        local below = stack[#stack - 1]
        if type(below) == "string" and below:match("^@") then
          table.insert(arityStack, 0)
        end
      end
    elseif ")" == token then
      local foundMatch = false
      while #stack > 0 do
        if "(" == stack[#stack] then
          foundMatch = true
          break
        end
        table.insert(output, table.remove(stack))
      end
      if not foundMatch then
        local errMsg = string.format("Mismatched ')' at position %d in expression: %s", index, expressionStr)
        _SP.Logger.LogError("AffixSystem:s_CSM_A_ExpressionParser. " .. errMsg)
        return nil, errMsg
      end
      table.remove(stack)
      if #stack > 0 and type(stack[#stack]) == "string" and stack[#stack]:match("^@") then
        local commaCount = table.remove(arityStack)
        local arity = 0 == commaCount and "(" == prevToken and 0 or commaCount + 1
        local opStr = table.remove(stack)
        table.insert(output, {op = opStr, arity = arity})
      end
    elseif "]" == token then
      local foundMatch = false
      while #stack > 0 do
        if "[" == stack[#stack] then
          foundMatch = true
          break
        end
        table.insert(output, table.remove(stack))
      end
      if not foundMatch then
        local errMsg = string.format("Mismatched ']' at position %d in expression: %s", index, expressionStr)
        _SP.Logger.LogError("AffixSystem:s_CSM_A_ExpressionParser. " .. errMsg)
        return nil, errMsg
      end
      table.remove(stack)
      local commaCount = table.remove(arityStack)
      local arity = 0 == commaCount and "[" == prevToken and 0 or commaCount + 1
      if #stack > 0 then
        local opStr = table.remove(stack)
        table.insert(output, {op = opStr, arity = arity})
      end
    end
    prevToken, prevTokenType = token, tokenType
    index = index + 1
  end
  for i = #stack, 1, -1 do
    if "(" == stack[i] or "[" == stack[i] then
      local errMsg = string.format("Unmatched '%s' in expression: %s", stack[i], expressionStr)
      _SP.Logger.LogError("AffixSystem:s_CSM_A_ExpressionParser. " .. errMsg)
      return nil, errMsg
    end
  end
  while #stack > 0 do
    table.insert(output, table.remove(stack))
  end
  local formattedOutput = {}
  
  local function formatStringToken(v)
    if "__ABSENT__" == v then
      table.insert(formattedOutput, {type = "Absent"})
    elseif v:match("@%d") or v:match("@%a") then
      table.insert(formattedOutput, {
        type = "Operators",
        value = v:sub(2),
        arity = 0
      })
    elseif tonumber(v) then
      table.insert(formattedOutput, {
        type = "Operands",
        value = tonumber(v)
      })
    elseif "u-" == v or "!" == v then
      table.insert(formattedOutput, {
        type = "Operators",
        value = v,
        arity = 1
      })
    elseif "+" == v or "-" == v or "*" == v or "/" == v or ">" == v or "<" == v or "=" == v or ">=" == v or "<=" == v or "==" == v or "!=" == v or "&" == v or "|" == v then
      table.insert(formattedOutput, {
        type = "Operators",
        value = v,
        arity = 2
      })
    elseif "_" == v then
      table.insert(formattedOutput, {type = "Absent"})
    elseif v:match("^[%w_]+$") then
      table.insert(formattedOutput, {type = "Operands", value = v})
    else
      _SP.Logger.LogWarn("AffixSystem:s_CSM_A_ExpressionParser. Invalid token in postfix: " .. tostring(v))
    end
  end
  
  for _, v in ipairs(output) do
    if type(v) == "table" and v.op then
      local opStr = v.op
      local opValue = opStr:sub(2)
      table.insert(formattedOutput, {
        type = "Operators",
        value = opValue,
        arity = v.arity
      })
    elseif "string" == type(v) then
      formatStringToken(v)
    end
  end
  return formattedOutput
end

function s_CSM_A_ExpressionParser:parseExpression(input)
  if nil == input then
    return nil, "expression is nil"
  end
  local inputType = type(input)
  if "string" ~= inputType then
    if "number" == inputType then
      input = tostring(input)
    else
      return nil, "expression type " .. tostring(inputType) .. " is invalid"
    end
  end
  input = input:gsub("[%s\r\n]", "")
  local postfixExpression, errMsg = convertToPostfix(input)
  if not postfixExpression then
    return nil, errMsg
  end
  return postfixExpression
end

function s_CSM_A_ExpressionParser:OnConstruct(waitingList)
  self.ASTCache = {}
  _SP.Logger.Log("SMC_Common_Affix:s_CSM_A_ExpressionParser: ExpressionParser Constructed")
end

function s_CSM_A_ExpressionParser:OnInitialize(waitingList)
end

function s_CSM_A_ExpressionParser:OnActive()
end

function s_CSM_A_ExpressionParser:OnClear(waitingList)
  self.ASTCache = {}
end

function s_CSM_A_ExpressionParser:OnUnInitialize()
  self.ASTCache = nil
end

function s_CSM_A_ExpressionParser:ParseAffixExpressions(trigger, condition, behavior)
  local parsedTrigger, errTrigger = self:parseExpression(trigger)
  if not parsedTrigger then
    _SP.Logger.LogError("AffixSystem:s_CSM_A_ExpressionParser. Failed to parse Trigger: " .. tostring(errTrigger))
    return nil, "Trigger parse error: " .. tostring(errTrigger)
  end
  local parsedCondition, errCondition = self:parseExpression(condition)
  if not parsedCondition then
    _SP.Logger.LogError("AffixSystem:s_CSM_A_ExpressionParser. Failed to parse Condition: " .. tostring(errCondition))
    return nil, "Condition parse error: " .. tostring(errCondition)
  end
  local parsedBehavior, errBehavior = self:parseExpression(behavior)
  if not parsedBehavior then
    _SP.Logger.LogError("AffixSystem:s_CSM_A_ExpressionParser. Failed to parse Behavior: " .. tostring(errBehavior))
    return nil, "Behavior parse error: " .. tostring(errBehavior)
  end
  return {
    Trigger = parsedTrigger,
    Condition = parsedCondition,
    Behavior = parsedBehavior
  }
end

return s_CSM_A_ExpressionParser
