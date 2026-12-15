local RichTextParser_Address = _SP.MakeClass("Util/RichTextUtil/RichTextParserBase")

function RichTextParser_Address:GetParserType()
  return self.RichTextUtilConfig.ParserType.Address
end

function RichTextParser_Address:GetRegEx()
  return "<Address%s+.-</Address>"
end

RichTextParser_Address.AddressInterval = {
  [_SP.MultiLanguageManager.Config.LanguageType.c_en] = ", ",
  [_SP.MultiLanguageManager.Config.LanguageType.c_ja] = " ",
  [_SP.MultiLanguageManager.Config.LanguageType.c_ko] = " ",
  [_SP.MultiLanguageManager.Config.LanguageType.c_vi] = ", ",
  [_SP.MultiLanguageManager.Config.LanguageType.c_zh] = " ",
  [_SP.MultiLanguageManager.Config.LanguageType.c_zhhk] = " ",
  [_SP.MultiLanguageManager.Config.LanguageType.c_zhtw] = " ",
  [_SP.MultiLanguageManager.Config.LanguageType.c_th] = " ",
  [_SP.MultiLanguageManager.Config.LanguageType.c_de] = ", ",
  [_SP.MultiLanguageManager.Config.LanguageType.c_fr] = ", ",
  [_SP.MultiLanguageManager.Config.LanguageType.c_pt] = ", ",
  [_SP.MultiLanguageManager.Config.LanguageType.c_ru] = ", ",
  [_SP.MultiLanguageManager.Config.LanguageType.c_es] = ", ",
  [_SP.MultiLanguageManager.Config.LanguageType.c_id] = ", "
}

function RichTextParser_Address:ParseMatchedLine(MatchedLine)
  local AddressTable = {}
  local content = string.match(MatchedLine, "<Address%s+([^>]-%S)%s*>")
  for s in string.gmatch(content, "([^|]+)") do
    table.insert(AddressTable, s)
  end
  local TransAddress = {}
  for i, v in ipairs(AddressTable) do
    local number = string.match(v, "{(.-)}")
    if number then
      local newStr = string.gsub(v, "{.-}", "")
      TransAddress[#TransAddress + 1] = number .. _SP.MultiLanguageManager:GetLanguageTransData(tonumber(newStr))
    else
      TransAddress[#TransAddress + 1] = _SP.MultiLanguageManager:GetLanguageTransData(tonumber(v))
    end
  end
  local IntervalStr = RichTextParser_Address.AddressInterval[_SP.MultiLanguageManager.LanguageTable]
  local LanguageType = _SP.MultiLanguageManager:GetLanguageTransData(1000100022)
  if 1 == tonumber(LanguageType) then
    if #TransAddress >= 1 then
      local result = TransAddress[1]
      for i = 2, #TransAddress do
        result = result .. IntervalStr .. TransAddress[i]
      end
      return result
    end
  elseif #TransAddress >= 1 then
    local result = TransAddress[#TransAddress]
    for i = #TransAddress - 1, 1, -1 do
      result = result .. IntervalStr .. TransAddress[i]
    end
    return result
  end
end

return RichTextParser_Address
