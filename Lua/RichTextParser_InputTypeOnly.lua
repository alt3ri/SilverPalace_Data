local RichTextParser_InputTypeOnly = _SP.MakeClass("Util/RichTextUtil/RichTextParserBase")

function RichTextParser_InputTypeOnly:GetParserType()
  return self.RichTextUtilConfig.ParserType.InputTypeOnly
end

function RichTextParser_InputTypeOnly:GetRegEx()
  return "<InputTypeOnly Type=\".-\">.-</InputTypeOnly>"
end

function RichTextParser_InputTypeOnly:ParseMatchedLine(MatchedLine)
  local InputTypeContent = string.match(MatchedLine, "Type=\"(.-)\"")
  if not InputTypeContent then
    _SP.Logger.LogWarn("RichTextParser_InputTypeOnly:ParseMatchedLine - %s Cannot find InputTypeContent", MatchedLine)
    return ""
  end
  local InputTypeList = _SP.SPUtil.split(InputTypeContent, ",")
  local DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if InputTypeList then
    local Ret = ""
    local CurInputDeviceName = ""
    if 1 == DeviceType then
      CurInputDeviceName = "Keyboard"
    elseif 2 == DeviceType then
      CurInputDeviceName = "Gamepad"
    elseif 3 == DeviceType then
      CurInputDeviceName = "Touch"
    end
    for _, InputType in ipairs(InputTypeList) do
      if InputType == CurInputDeviceName then
        Ret = string.match(MatchedLine, "<InputTypeOnly Type=\".-\">(.-)</InputTypeOnly>")
        return Ret
      end
    end
  end
  return ""
end

return RichTextParser_InputTypeOnly
