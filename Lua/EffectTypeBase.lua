local EffectTypeBase = {}
local HouseEffectValue = _SP.DataManager.DataEnumTypeConfig.HouseEffectValue
local lt_BW_H_TimedItemOutputValue = require("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/lt_BW_H_TimedItemOutputValue")

function EffectTypeBase:IsEffective(effectRow, context)
  _SP.Logger.LogWarn("EffectTypeBase:IsEffective is not implemented, ID=%s, EffectType=%s", tostring(effectRow.ID), tostring(effectRow.EffectType))
  return false
end

function EffectTypeBase:ParseEffectValue(effectValueArr)
  if not effectValueArr then
    return {}
  end
  return effectValueArr
end

function EffectTypeBase:GetTitle(effectRow, levelIndex)
  local titleID = effectRow.EffectTitle
  if not titleID or 0 == titleID then
    return ""
  end
  local text = _SP.MultiLanguageManager:GetLanguageTransData(titleID)
  if not text or "" == text then
    return ""
  end
  return string.gsub(text, "{0}", tostring(levelIndex))
end

function EffectTypeBase:GetDescription(effectRow, effectValue, levelIndex)
  local descID = effectRow.EffectDesc
  if not descID or 0 == descID then
    return ""
  end
  local text = _SP.MultiLanguageManager:GetLanguageTransData(descID)
  if not text or "" == text then
    return ""
  end
  local typeText = self:_buildDescriptionType(effectRow, effectValue) or ""
  local safeType = tostring(typeText):gsub("%%", "%%%%")
  text = string.gsub(text, "{0}", safeType)
  local params = self:_buildDescriptionParams(effectRow, effectValue) or {}
  for i, p in ipairs(params) do
    if nil ~= p then
      local safe = tostring(p):gsub("%%", "%%%%")
      text = string.gsub(text, "{" .. tostring(i) .. "}", safe)
    end
  end
  return text
end

function EffectTypeBase:_buildDescriptionType(effectRow, effectValue)
  return ""
end

function EffectTypeBase:_buildDescriptionParams(effectRow, effectValue)
  local targetType = effectRow.EffectTargetType
  if targetType == HouseEffectValue.Attribute then
    return {
      self:_buildAttributeParam(effectValue)
    }
  elseif targetType == HouseEffectValue.Money then
    return {
      tostring(effectValue and effectValue[1] or 0)
    }
  elseif targetType == HouseEffectValue.IntelCoinRate then
    return {
      tostring(effectValue and effectValue[1] or 0) .. "%"
    }
  elseif targetType == HouseEffectValue.Reward then
    return {
      self:_buildRewardParam(effectValue)
    }
  elseif targetType == HouseEffectValue.TimedItemOutput then
    return self:_buildTimedItemOutputParams(effectRow, effectValue)
  end
  return {}
end

function EffectTypeBase:_buildTimedItemOutputParams(effectRow, effectValue)
  local empty = {
    "",
    "",
    "",
    "",
    ""
  }
  if type(effectValue) ~= "table" then
    return empty
  end
  local parsed = lt_BW_H_TimedItemOutputValue:Parse({
    EffectValue1 = effectValue,
    ID = effectRow and effectRow.ID or "?"
  })
  if not parsed then
    return empty
  end
  local produceName = parsed.produce_item_id and parsed.produce_item_id > 0 and self:_GetItemDisplayName(parsed.produce_item_id) or ""
  local consumeName = parsed.consume_money_id and parsed.consume_money_id > 0 and self:_GetMoneyDisplayName(parsed.consume_money_id) or ""
  return {
    produceName,
    tostring(parsed.produce_amount),
    consumeName,
    tostring(parsed.consume_amount),
    tostring(math.floor(parsed.interval_seconds / 60))
  }
end

function EffectTypeBase:_GetMoneyDisplayName(moneyID)
  if not moneyID or moneyID <= 0 then
    return ""
  end
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MoneyTable, moneyID)
  if not row then
    _SP.Logger.LogWarn("EffectTypeBase:_GetMoneyDisplayName P_MoneyTable row missing, moneyID=%s", tostring(moneyID))
    return tostring(moneyID)
  end
  return self:_GetItemDisplayName(row.ItemID)
end

function EffectTypeBase:_GetItemDisplayName(itemID)
  if not itemID or itemID <= 0 then
    return ""
  end
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, itemID)
  if not row or not row.Name then
    _SP.Logger.LogWarn("EffectTypeBase:_GetItemDisplayName C_ItemUITable row/Name missing, itemID=%s", tostring(itemID))
    return tostring(itemID)
  end
  local text = _SP.MultiLanguageManager:GetLanguageTransData(row.Name)
  if not text or "" == text then
    return tostring(itemID)
  end
  return text
end

function EffectTypeBase:_buildAttributeParam(effectValue)
  if not effectValue then
    return ""
  end
  local parts = {}
  local PropertyNameText = self.SubModuleConfig.PropertyNameText
  for i = 1, 3 do
    local v = tonumber(effectValue[i]) or 0
    if 0 ~= v then
      local name = _SP.MultiLanguageManager:GetLanguageTransData(PropertyNameText[i]) or ""
      table.insert(parts, name .. "+" .. tostring(v))
    end
  end
  return table.concat(parts, " ")
end

function EffectTypeBase:_buildRewardParam(effectValue)
  if not effectValue then
    return ""
  end
  local parts = {}
  for _, entry in ipairs(effectValue) do
    local str = tostring(entry)
    local itemIDStr, countStr = string.match(str, "^(%d+)=(%d+)$")
    if itemIDStr then
      local itemID = tonumber(itemIDStr)
      local count = countStr
      local itemName = tostring(itemID)
      local itemUIRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, itemID)
      if itemUIRow and itemUIRow.Name then
        local nameText = _SP.MultiLanguageManager:GetLanguageTransData(itemUIRow.Name)
        if nameText and "" ~= nameText then
          itemName = nameText
        end
      end
      table.insert(parts, itemName .. "x" .. count)
    end
  end
  return table.concat(parts, " ")
end

return EffectTypeBase
