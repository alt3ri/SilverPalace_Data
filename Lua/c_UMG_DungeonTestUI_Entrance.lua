local c_UMG_DungeonTestUI_Entrance = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DungeonTestUI_Entrance:OnInitialize()
  self._system = self:GetSubModuleSystem("EntranceUI")
  self._view_input_box = self.ViewModel:GetWidgetLuaObject("UMG_DungeonTestUI_InputBox")
  self._dungeon_list = {}
  self._current_dungeon_id = 0
  self._current_team_member_list = {}
  for i = 1, 4 do
    self._current_team_member_list[i] = {
      character_id = 0,
      level = 1,
      constellation = 0
    }
  end
end

function c_UMG_DungeonTestUI_Entrance:OnShow()
  self._text_changed_bind_id = self._view_input_box:RegisterTextChangedDelegate(self, self._ApplyDungeonFilter)
  self._text_committed_bind_id = self._view_input_box:RegisterTextCommittedDelegate(self, self._ApplyDungeonFilter)
  self:_ApplyDungeonFilter(self._view_input_box:GetText())
  self:_CheckCanBegin()
  self:_ResetCharacterList()
  self:_ResetSlotList()
end

function c_UMG_DungeonTestUI_Entrance:OnHidden()
  if self._text_changed_bind_id ~= nil then
    self._view_input_box:UnRegisterTextChangedDelegate(self._text_changed_bind_id)
    self._text_changed_bind_id = nil
  end
  if nil ~= self._text_committed_bind_id then
    self._view_input_box:UnRegisterTextCommittedDelegate(self._text_committed_bind_id)
    self._text_committed_bind_id = nil
  end
  self.WidgetBP.List_Info:ClearItems()
  self.WidgetBP.List_HeadIcon:ClearItems()
  self.WidgetBP.List_Slot:ClearItems()
end

function c_UMG_DungeonTestUI_Entrance:OnUnInitialize()
end

function c_UMG_DungeonTestUI_Entrance:_ResetDungeonList()
  self.WidgetBP.List_Info:BP_ResetItems(#self._dungeon_list)
end

function c_UMG_DungeonTestUI_Entrance:_ResetCharacterList()
  self.WidgetBP.List_HeadIcon:BP_ResetItems(#self._system:GetCharacterIDList())
end

function c_UMG_DungeonTestUI_Entrance:_ResetSlotList()
  self.WidgetBP.List_Slot:BP_ResetItems(4)
end

function c_UMG_DungeonTestUI_Entrance:_ApplyDungeonFilter(text)
  _SP.SPUtil.ResetTable(self._dungeon_list)
  local found = false
  local full_dungeon_list = self._system:GetDungeonDataList()
  for _, dungeon_data in ipairs(full_dungeon_list) do
    if string.find(dungeon_data.title, text) then
      self._dungeon_list[#self._dungeon_list + 1] = dungeon_data
      if self._current_dungeon_id == dungeon_data.id then
        found = true
      end
    end
  end
  if not found then
    self._current_dungeon_id = 0
    self:_CheckCanBegin()
  end
  self:_ResetDungeonList()
end

function c_UMG_DungeonTestUI_Entrance:_CheckCanBegin()
  if 0 == self._current_dungeon_id then
    self.WidgetBP.Btn_Begin:WBPSetDisable(true)
    return false
  end
  local result = false
  for _, team_member in ipairs(self._current_team_member_list) do
    if team_member.character_id > 0 then
      result = true
      break
    end
  end
  self.WidgetBP.Btn_Begin:WBPSetDisable(not result)
  return result
end

function c_UMG_DungeonTestUI_Entrance:BindEvent_Btn_Begin_ButtonClickedEvent()
  if not self:_CheckCanBegin() then
    return
  end
  self._system:OnDungeonConfirm(self._current_dungeon_id, self._current_team_member_list)
end

function c_UMG_DungeonTestUI_Entrance:GetDungeonData(index)
  return self._dungeon_list[index]
end

function c_UMG_DungeonTestUI_Entrance:GetCurrentDungeonID()
  return self._current_dungeon_id
end

function c_UMG_DungeonTestUI_Entrance:SetCurrentDungeonID(dungeon_id)
  self._current_dungeon_id = dungeon_id
  self:_CheckCanBegin()
  self:_ResetDungeonList()
end

function c_UMG_DungeonTestUI_Entrance:GetCharacterID(index)
  return self._system:GetCharacterIDList()[index]
end

function c_UMG_DungeonTestUI_Entrance:GetTeamMember(index)
  return self._current_team_member_list[index]
end

function c_UMG_DungeonTestUI_Entrance:IsTeamMember(character_id)
  for i, existing_team_member in ipairs(self._current_team_member_list) do
    if existing_team_member.character_id == character_id then
      return true
    end
  end
  return false
end

function c_UMG_DungeonTestUI_Entrance:AddTeamMember(character_id)
  local index = 0
  for i, existing_team_member in ipairs(self._current_team_member_list) do
    if existing_team_member.character_id == character_id then
      return
    end
    if 0 == existing_team_member.character_id then
      existing_team_member.character_id = character_id
      index = i
      break
    end
  end
  if 0 == index then
    return
  end
  self:_CheckCanBegin()
  self:_ResetCharacterList()
  self:_ResetSlotList()
end

function c_UMG_DungeonTestUI_Entrance:RemoveTeamMember(character_id)
  if 0 == character_id then
    return
  end
  local index = 0
  for i, existing_team_member in ipairs(self._current_team_member_list) do
    if existing_team_member.character_id == character_id then
      existing_team_member.character_id = 0
      index = i
    elseif 0 ~= index then
      self._current_team_member_list[i - 1].character_id = existing_team_member.character_id
      existing_team_member.character_id = 0
    end
  end
  if 0 == index then
    return
  end
  self:_CheckCanBegin()
  self:_ResetCharacterList()
  self:_ResetSlotList()
end

return c_UMG_DungeonTestUI_Entrance
