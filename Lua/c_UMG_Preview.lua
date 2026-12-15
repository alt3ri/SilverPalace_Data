local c_UMG_Preview = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Preview:OnInitialize()
end

function c_UMG_Preview:OnUnInitialize()
end

function c_UMG_Preview:OnShow()
  self:MLET_OnTextChanged(self.WidgetBP.MLET:GetText())
end

function c_UMG_Preview:OnHidden()
end

function c_UMG_Preview:json_escape(str)
  str = str:gsub("\\", "\\\\")
  str = str:gsub("\"", "\\\"")
  str = str:gsub("\b", "\\b")
  str = str:gsub("\f", "\\f")
  str = str:gsub("\n", "\\n")
  str = str:gsub("\r", "\\r")
  str = str:gsub("\t", "\\t")
  return str
end

function c_UMG_Preview:Button_Copy_Escape_OnButtonClicked()
  local Text = self.WidgetBP.SPRichTextBlock:GetText()
  local escaped = self:json_escape(Text)
  UE.USPFunctionLibrary.ClipboardCopy(escaped)
end

function c_UMG_Preview:Button_Copy_OnButtonClicked()
  local Text = self.WidgetBP.SPRichTextBlock:GetText()
  UE.USPFunctionLibrary.ClipboardCopy(Text)
end

function c_UMG_Preview:MLET_OnTextChanged(content)
  content = self:AutoAddLineBreak(content)
  self.WidgetBP.SPRichTextBlock:SetText(content)
end

function c_UMG_Preview:AutoAddLineBreak(content)
  local segments = {}
  local pattern = "(.-)(<Title[23]>.-</>)"
  local pos = 1
  while true do
    local s, e, preText, tagBlock = content:find(pattern, pos)
    if not s then
      table.insert(segments, content:sub(pos))
      break
    end
    if "" ~= preText then
      table.insert(segments, preText)
    end
    table.insert(segments, tagBlock)
    pos = e + 1
  end
  local lastTitle2Index, lastTitle3Index
  for i = 1, #segments do
    local segment = segments[i]
    local tag = segment:match("<(Title[23])>")
    if "Title2" == tag then
      if lastTitle2Index then
        segments[i] = "\n" .. segment
      end
      lastTitle2Index = i
    elseif "Title3" == tag then
      if lastTitle3Index then
        local hasTitle2Between = false
        for j = lastTitle3Index + 1, i - 1 do
          if segments[j]:match("<Title2>") then
            hasTitle2Between = true
            break
          end
        end
        if not hasTitle2Between then
          segments[i] = "\n" .. segment
        end
      end
      lastTitle3Index = i
    end
  end
  content = table.concat(segments)
  return content
end

function c_UMG_Preview:Button_Close_OnButtonClicked()
  self.ViewModel:CloseWidget("UMG_Preview")
end

return c_UMG_Preview
