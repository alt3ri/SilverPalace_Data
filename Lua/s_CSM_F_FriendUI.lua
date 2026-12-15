local s_CSM_F_FriendUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_F_FriendUI:OnConstruct(WaitingList)
end

function s_CSM_F_FriendUI:OnInitialize(WaitingList)
end

function s_CSM_F_FriendUI:OnInitializeNetworkData(WaitingList)
end

function s_CSM_F_FriendUI:OnActive()
end

function s_CSM_F_FriendUI:OnClear(WaitingList)
end

function s_CSM_F_FriendUI:GetCurrentTabID()
  if self.CurrentTabID ~= nil then
    return self.CurrentTabID
  end
  local TabContainer = self.ParentSubModule and self.ParentSubModule:GetMainFrameModule()
  local TabID = TabContainer and TabContainer.SubModuleConfig and TabContainer.SubModuleConfig.TabID
  return TabID and TabID.FriendList or 2
end

function s_CSM_F_FriendUI:SetCurrentTabIDFromTabContent(tab_content)
  local CustomData = tab_content and tab_content.CustomData
  if type(CustomData) == "table" and CustomData.ID ~= nil then
    self.CurrentTabID = CustomData.ID
    return
  end
  self.CurrentTabID = nil
end

function s_CSM_F_FriendUI:ClearCurrentTabID()
  self.CurrentTabID = nil
end

function s_CSM_F_FriendUI:GetFriendAddSearchKeywordMaxLength()
  local Socialization = self:GetOtherSubModule("Socialization")
  local MaxLength = Socialization and Socialization.GetSearchFriendKeywordLength and tonumber(Socialization:GetSearchFriendKeywordLength())
  return MaxLength or 20
end

function s_CSM_F_FriendUI:GetFriendAddSearchKeywordLength(Text)
  if type(Text) ~= "string" then
    return 0
  end
  local GetUtf8CharLength = _SP.SPUtil.GetUtf8CharLength
  local Length = 0
  local Index = 1
  while Index <= #Text do
    local CharLength = GetUtf8CharLength(string.byte(Text, Index))
    if type(CharLength) ~= "number" or CharLength < 1 or 0 ~= CharLength % 1 then
      break
    end
    Length = Length + (CharLength > 1 and 2 or 1)
    Index = Index + CharLength
  end
  return Length
end

function s_CSM_F_FriendUI:ClipFriendAddSearchKeyword(Text)
  local InputText = tostring(Text)
  local MaxLength = self:GetFriendAddSearchKeywordMaxLength()
  if MaxLength >= self:GetFriendAddSearchKeywordLength(InputText) then
    return InputText
  end
  local Count = 0
  local Result = {}
  for _, Code in utf8.codes(InputText) do
    local Char = utf8.char(Code)
    local CharCount = self:GetFriendAddSearchKeywordLength(Char)
    if MaxLength < Count + CharCount then
      break
    end
    Count = Count + CharCount
    Result[#Result + 1] = Char
  end
  return table.concat(Result)
end

function s_CSM_F_FriendUI:OnUnInitialize()
  self.CurrentTabID = nil
end

return s_CSM_F_FriendUI
