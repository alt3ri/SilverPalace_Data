local RichTextParser_InputActionImage = _SP.MakeClass("Util/RichTextUtil/RichTextParserBase")

function RichTextParser_InputActionImage:GetParserType()
  return self.RichTextUtilConfig.ParserType.InputActionImage
end

function RichTextParser_InputActionImage:GetRegEx()
  return "<RickTextImage_Input.->"
end

function RichTextParser_InputActionImage:ParseMatchedLine(MatchedLine)
  local GameSettingSubModule = self:GetSubModule("GameSettingSubModule")
  if nil == GameSettingSubModule then
    return ""
  end
  local ActionName = string.match(MatchedLine, "Key=\"(.-)\"")
  if not ActionName then
    return ""
  end
  local width = string.match(MatchedLine, "width=\"(.-)\"")
  local height = string.match(MatchedLine, "height=\"(.-)\"")
  local ButtonKey = GameSettingSubModule:GetPlayerMappingCurrentKey(ActionName)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    if "Gamepad_Y" == ActionName then
      ButtonKey = "Gamepad_FaceButton_Top"
    elseif "Gamepad_A" == ActionName then
      ButtonKey = "Gamepad_FaceButton_Bottom"
    elseif "Gamepad_B" == ActionName then
      ButtonKey = "Gamepad_FaceButton_Right"
    elseif "Gamepad_X" == ActionName then
      ButtonKey = "Gamepad_FaceButton_Left"
    elseif "Gamepad_Menu" == ActionName then
      ButtonKey = "Gamepad_Special_Right"
    end
  end
  local parts = {}
  if "None" ~= ButtonKey then
    parts[#parts + 1] = "<img id=\""
    parts[#parts + 1] = ButtonKey .. "\""
    if width or height then
      local stretch = string.match(MatchedLine, "stretch=\"(.-)\"") or "Fill"
      if width then
        parts[#parts + 1] = " width=\"" .. width .. "\""
      end
      if height then
        parts[#parts + 1] = " height=\"" .. height .. "\""
      end
      parts[#parts + 1] = " stretch=\"" .. stretch .. "\""
    end
    parts[#parts + 1] = "/>"
  end
  local Ret = ""
  Ret = table.concat(parts)
  return Ret
end

return RichTextParser_InputActionImage
