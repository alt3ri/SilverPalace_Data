local s_MT_TmpTeamDebugGMUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local DEBUG_PANEL_CONTROLLER_PATH = "Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_DebugPanel"
local GM_PANEL_NAME = "\232\129\148\230\156\186\230\149\176\229\128\188\230\181\139\232\175\149"
local STATUS_TITLE = "\231\138\182\230\128\129"
local SELECTED_INFO_TITLE = "\229\189\147\229\137\141\233\133\141\231\189\174"
local START_CHALLENGE_TITLE = "\229\188\128\229\167\139\230\140\145\230\136\152"
local EMPTY_OPTION = "\230\156\170\233\128\137\230\139\169"
local TEAM_SLOT_COUNT = 4
local TEAM_START_INST_ID = 100000

local function ToNumber(value)
  if type(value) == "number" then
    return value
  end
  if type(value) == "string" then
    return tonumber(value)
  end
  return nil
end

function s_MT_TmpTeamDebugGMUISystem:OnConstruct(waitingList)
  self:ResetGMInfo()
end

function s_MT_TmpTeamDebugGMUISystem:OnInitialize(waitingList)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if self.PlayerDetailDataModule == nil then
    _SP.Logger.LogWarn("s_MT_TmpTeamDebugGMUISystem:OnInitialize PlayerDetailDataModule is nil")
  end
end

function s_MT_TmpTeamDebugGMUISystem:OnActive()
  self:InitGMInfo()
end

function s_MT_TmpTeamDebugGMUISystem:OnClear(waitingList)
  self:ResetGMInfo()
end

function s_MT_TmpTeamDebugGMUISystem:OnUnInitialize()
  self:_UnRegisterTeamRoleCreatedCallback()
end

function s_MT_TmpTeamDebugGMUISystem:ResetGMInfo()
  self:_UnRegisterTeamRoleCreatedCallback()
  self.GMPanelInitialized = false
  self.DebugStartChallengeInputRows = nil
  self.SelectedCharacterGroupIDList = {}
  self.SelectedCharacterLevelList = {}
  self.SelectedCharacterConstellationList = {}
  self.ResolvedTeamList = nil
  self.LastAppliedInstIDList = nil
  self.StatusText = "Ready"
  self.WaitLoadTeam = false
end

function s_MT_TmpTeamDebugGMUISystem:_GetPlayerDetailDataModule()
  if self.PlayerDetailDataModule == nil then
    self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  end
  return self.PlayerDetailDataModule
end

function s_MT_TmpTeamDebugGMUISystem:_GetAutoFightTeamSystem()
  local PlayerDetailDataModule = self:_GetPlayerDetailDataModule()
  return PlayerDetailDataModule and PlayerDetailDataModule:GetSubModuleSystem("AutoFightTeam") or nil
end

function s_MT_TmpTeamDebugGMUISystem:_GetTeamDataSystem()
  local PlayerDetailDataModule = self:_GetPlayerDetailDataModule()
  return PlayerDetailDataModule and PlayerDetailDataModule:GetSubModuleSystem("TeamData") or nil
end

function s_MT_TmpTeamDebugGMUISystem:_ParseOptionID(raw_value)
  local direct_id = ToNumber(raw_value)
  if nil ~= direct_id then
    return direct_id
  end
  local raw_text = tostring(raw_value or "")
  local id_text = string.match(raw_text, "^%s*(%d+)")
  return ToNumber(id_text)
end

function s_MT_TmpTeamDebugGMUISystem:_FindOptionByID(option_list, id)
  id = ToNumber(id)
  if nil == id then
    return nil
  end
  for _, option in ipairs(option_list or {}) do
    if self:_ParseOptionID(option) == id then
      return option
    end
  end
  return nil
end

function s_MT_TmpTeamDebugGMUISystem:_BuildCharacterOption(character_info)
  local level_list = character_info.Levels or {}
  local constellation_list = character_info.Constellations or {}
  local unique_level_list = {}
  local constellations_by_level = {}
  for index, level in ipairs(level_list) do
    local constellations = constellations_by_level[level]
    if nil == constellations then
      constellations = {}
      constellations_by_level[level] = constellations
      unique_level_list[#unique_level_list + 1] = level
    end
    local constellation = constellation_list[index]
    if nil ~= constellation and nil == _SP.FindValueKeyInTbl(constellations, constellation) then
      constellations[#constellations + 1] = constellation
    end
  end
  local level_text_list = {}
  for _, level in ipairs(unique_level_list) do
    local constellations = constellations_by_level[level]
    table.sort(constellations)
    if #constellations > 1 or nil ~= constellations[1] and 0 ~= constellations[1] then
      level_text_list[#level_text_list + 1] = string.format("%s(C%s)", tostring(level), table.concat(constellations, "/"))
    else
      level_text_list[#level_text_list + 1] = tostring(level)
    end
  end
  local level_text = table.concat(level_text_list, "/")
  return string.format("%s | %s | Char:%s | Lv:%s", tostring(character_info.CharacterGroupID), tostring(character_info.DisplayName or "Unknown"), tostring(character_info.CharacterID or "-"), "" ~= level_text and level_text or "-")
end

function s_MT_TmpTeamDebugGMUISystem:_BuildCharacterOptionList()
  local option_list = {EMPTY_OPTION}
  local AutoFightTeamSystem = self:_GetAutoFightTeamSystem()
  if nil == AutoFightTeamSystem then
    return option_list
  end
  for _, character_info in ipairs(AutoFightTeamSystem:GetDebugCharacterList() or {}) do
    option_list[#option_list + 1] = self:_BuildCharacterOption(character_info)
  end
  return option_list
end

function s_MT_TmpTeamDebugGMUISystem:_BuildSlotSelectionList(slot_input_list)
  local selection_list = {}
  local selected_character_group_id_list = {}
  local selected_character_level_list = {}
  local selected_character_constellation_list = {}
  for slot_index = 1, TEAM_SLOT_COUNT do
    local slot_input = slot_input_list and slot_input_list[slot_index] or nil
    local character_group_id = nil ~= slot_input and self:_ParseOptionID(slot_input.CharacterOption) or nil
    local level = nil ~= slot_input and ToNumber(slot_input.LevelText) or nil
    local constellation = nil ~= slot_input and slot_input.ConstellationText or nil
    selected_character_group_id_list[slot_index] = character_group_id
    selected_character_level_list[slot_index] = level
    selected_character_constellation_list[slot_index] = constellation
    if nil ~= character_group_id and character_group_id > 0 then
      selection_list[#selection_list + 1] = {
        CharacterGroupID = character_group_id,
        Level = level,
        Constellation = constellation,
        SlotIndex = slot_index
      }
    end
  end
  self.SelectedCharacterGroupIDList = selected_character_group_id_list
  self.SelectedCharacterLevelList = selected_character_level_list
  self.SelectedCharacterConstellationList = selected_character_constellation_list
  return selection_list
end

function s_MT_TmpTeamDebugGMUISystem:_BuildSelectedStatusText()
  local line_list = {}
  local selected_slot_text_list = {}
  for slot_index = 1, TEAM_SLOT_COUNT do
    local character_group_id = self.SelectedCharacterGroupIDList and self.SelectedCharacterGroupIDList[slot_index] or nil
    local level = self.SelectedCharacterLevelList and self.SelectedCharacterLevelList[slot_index] or nil
    local constellation = self.SelectedCharacterConstellationList and self.SelectedCharacterConstellationList[slot_index] or nil
    if nil ~= character_group_id and character_group_id > 0 then
      selected_slot_text_list[#selected_slot_text_list + 1] = string.format("%d:%s@%s/C%s", slot_index, tostring(character_group_id), nil ~= level and tostring(level) or "\233\187\152\232\174\164", nil ~= constellation and "" ~= constellation and tostring(constellation) or "\233\187\152\232\174\1640")
    end
  end
  line_list[#line_list + 1] = string.format("\229\183\178\233\128\137\232\167\146\232\137\178: %s", #selected_slot_text_list > 0 and table.concat(selected_slot_text_list, ", ") or "(none)")
  if nil ~= self.ResolvedTeamList and #self.ResolvedTeamList > 0 then
    local resolved_text_list = {}
    for _, resolved in ipairs(self.ResolvedTeamList) do
      resolved_text_list[#resolved_text_list + 1] = string.format("%s:%s@%s/C%s->%s", tostring(resolved.SlotIndex or "-"), tostring(resolved.CharacterGroupID), tostring(resolved.MatchedLevel), tostring(resolved.MatchedConstellation), tostring(resolved.TmpCharacterID))
    end
    line_list[#line_list + 1] = "\229\183\178\232\167\163\230\158\144Tmp\232\167\146\232\137\178: " .. table.concat(resolved_text_list, ", ")
  end
  if nil ~= self.LastAppliedInstIDList and #self.LastAppliedInstIDList > 0 then
    line_list[#line_list + 1] = "\229\189\147\229\137\141\233\152\159\228\188\141InstID: " .. table.concat(self.LastAppliedInstIDList, ",")
  end
  return table.concat(line_list, "\n")
end

function s_MT_TmpTeamDebugGMUISystem:_BuildStartChallengeRow(slot_index, character_option_list)
  local character_group_id = self.SelectedCharacterGroupIDList and self.SelectedCharacterGroupIDList[slot_index] or nil
  local level = self.SelectedCharacterLevelList and self.SelectedCharacterLevelList[slot_index] or nil
  local constellation = self.SelectedCharacterConstellationList and self.SelectedCharacterConstellationList[slot_index] or nil
  local character_child = {
    type = "gmcombobox",
    padding_left = 20,
    alignment_v = "Center",
    params = {
      elements = character_option_list,
      value = self:_FindOptionByID(character_option_list, character_group_id) or character_option_list[1],
      searchbox = true
    }
  }
  character_child.params.clickobject = self
  
  function character_child.params.clickcallback(_, selected_value)
    character_child.params.value = selected_value
  end
  
  local level_child = {
    type = "input",
    padding_left = 20,
    alignment_v = "Center",
    params = {
      hinttext = "\231\173\137\231\186\167",
      value = nil ~= level and tostring(level) or "",
      width = 100
    }
  }
  
  function level_child.params.onvaluechanged(changed_value)
    level_child.params.value = changed_value
  end
  
  local constellation_child = {
    type = "input",
    padding_left = 20,
    alignment_v = "Center",
    params = {
      hinttext = "\229\145\189\229\186\167",
      value = nil ~= constellation and tostring(constellation) or "",
      width = 100
    }
  }
  
  function constellation_child.params.onvaluechanged(changed_value)
    constellation_child.params.value = changed_value
  end
  
  self.DebugStartChallengeInputRows[slot_index] = {
    CharacterInput = character_child,
    LevelInput = level_child,
    ConstellationInput = constellation_child
  }
  return {
    type = "horizontalbox",
    padding_top = 1 == slot_index and 0 or 8,
    padding_left = 20,
    params = {
      childs = {
        {
          type = "text",
          alignment_v = "Center",
          params = {
            context = string.format("\232\167\146\232\137\178%d", slot_index)
          }
        },
        character_child,
        level_child,
        constellation_child
      }
    }
  }
end

function s_MT_TmpTeamDebugGMUISystem:_BuildStartChallengeWidget(DebugPanel)
  self.DebugStartChallengeInputRows = {}
  local character_option_list = self:_BuildCharacterOptionList()
  local child_list = {}
  for slot_index = 1, TEAM_SLOT_COUNT do
    child_list[#child_list + 1] = self:_BuildStartChallengeRow(slot_index, character_option_list)
  end
  child_list[#child_list + 1] = {
    type = "button",
    padding_top = 12,
    padding_left = 20,
    params = {
      clickobject = self,
      clickcallback = self.OnStartChallengeFromWidget,
      childs = {
        {
          type = "text",
          params = {context = START_CHALLENGE_TITLE}
        }
      }
    }
  }
  return {
    type = "scrollbox",
    savetype = "tmpteam_debug_selector",
    title = START_CHALLENGE_TITLE,
    padding_top = DebugPanel.DefaultTopPadding,
    alignment_h = "Fill",
    params = {
      orientation = "vertical",
      thickness = {"30", "10"},
      childs = child_list
    }
  }
end

function s_MT_TmpTeamDebugGMUISystem:_AddOrEditStartChallengeWidget(DebugPanel)
  local main_tab_table = DebugPanel:GetOrAddMainTabTable(GM_PANEL_NAME)
  if nil == main_tab_table then
    return
  end
  local widget_table = self:_BuildStartChallengeWidget(DebugPanel)
  local cur_title_table = DebugPanel:GetCurTitleTable(main_tab_table, START_CHALLENGE_TITLE)
  if nil ~= cur_title_table then
    for key in pairs(cur_title_table) do
      cur_title_table[key] = nil
    end
    for key, value in pairs(widget_table) do
      cur_title_table[key] = value
    end
  else
    main_tab_table.content[#main_tab_table.content + 1] = widget_table
  end
end

function s_MT_TmpTeamDebugGMUISystem:_RefreshComboBoxChild(child_table, elements, value)
  if nil == child_table or nil == child_table.params then
    return
  end
  child_table.params.elements = elements
  child_table.params.value = value
  local child_widget = child_table.widget
  if not (nil ~= child_widget and child_widget:IsValid()) or nil == child_widget.ComboBox then
    return
  end
  local combo_box = child_widget.ComboBox
  combo_box:ClearOptions()
  for i = 1, #elements do
    combo_box:AddOption(elements[i])
  end
  combo_box:AddOption("options")
  combo_box:SetSelectedOption(value or "options")
end

function s_MT_TmpTeamDebugGMUISystem:_RefreshInputChild(child_table, value)
  if nil == child_table or nil == child_table.params then
    return
  end
  child_table.params.value = value
  local child_widget = child_table.widget
  if nil ~= child_widget and child_widget:IsValid() and nil ~= child_widget.EditableText_Para then
    child_widget.EditableText_Para:SetText(value)
  end
end

function s_MT_TmpTeamDebugGMUISystem:_RefreshStartChallengeWidget(DebugPanel)
  if self.DebugStartChallengeInputRows == nil then
    self:_AddOrEditStartChallengeWidget(DebugPanel)
    return
  end
  local character_option_list = self:_BuildCharacterOptionList()
  for slot_index = 1, TEAM_SLOT_COUNT do
    local row = self.DebugStartChallengeInputRows[slot_index]
    local character_group_id = self.SelectedCharacterGroupIDList and self.SelectedCharacterGroupIDList[slot_index] or nil
    local level = self.SelectedCharacterLevelList and self.SelectedCharacterLevelList[slot_index] or nil
    local constellation = self.SelectedCharacterConstellationList and self.SelectedCharacterConstellationList[slot_index] or nil
    self:_RefreshComboBoxChild(row and row.CharacterInput, character_option_list, self:_FindOptionByID(character_option_list, character_group_id) or EMPTY_OPTION)
    self:_RefreshInputChild(row and row.LevelInput, nil ~= level and tostring(level) or "")
    self:_RefreshInputChild(row and row.ConstellationInput, nil ~= constellation and tostring(constellation) or "")
  end
end

function s_MT_TmpTeamDebugGMUISystem:_ReadComboBoxChildValue(child_table)
  if nil == child_table then
    return nil
  end
  local child_widget = child_table.widget
  if nil ~= child_widget and child_widget:IsValid() and nil ~= child_widget.ComboBox then
    return child_widget.ComboBox:GetSelectedOption()
  end
  return child_table.params and child_table.params.value or nil
end

function s_MT_TmpTeamDebugGMUISystem:_ReadInputChildValue(child_table)
  if nil == child_table then
    return nil
  end
  local child_widget = child_table.widget
  if nil ~= child_widget and child_widget:IsValid() and nil ~= child_widget.EditableText_Para then
    return child_widget.EditableText_Para:GetText()
  end
  return child_table.params and child_table.params.value or nil
end

function s_MT_TmpTeamDebugGMUISystem:_CollectSlotInputList()
  local slot_input_list = {}
  for slot_index = 1, TEAM_SLOT_COUNT do
    local row = self.DebugStartChallengeInputRows and self.DebugStartChallengeInputRows[slot_index] or nil
    slot_input_list[slot_index] = {
      CharacterOption = self:_ReadComboBoxChildValue(row and row.CharacterInput),
      LevelText = self:_ReadInputChildValue(row and row.LevelInput),
      ConstellationText = self:_ReadInputChildValue(row and row.ConstellationInput)
    }
  end
  return slot_input_list
end

function s_MT_TmpTeamDebugGMUISystem:InitGMInfo()
  local DebugPanel = require(DEBUG_PANEL_CONTROLLER_PATH)
  if not self.GMPanelInitialized then
    self.GMPanelInitialized = true
    self:_AddOrEditStartChallengeWidget(DebugPanel)
  end
  self:RefreshGMInfo(self.StatusText or "Ready")
end

function s_MT_TmpTeamDebugGMUISystem:RefreshGMInfo(status_text)
  if nil ~= status_text then
    self.StatusText = status_text
  end
  local DebugPanel = require(DEBUG_PANEL_CONTROLLER_PATH)
  self:_RefreshStartChallengeWidget(DebugPanel)
end

function s_MT_TmpTeamDebugGMUISystem:_BuildTeamInstIDList(auto_fight_character_list, max_team_member, selection_list, resolved_list)
  local inst_id_list = {}
  for slot_index = 1, max_team_member do
    inst_id_list[slot_index] = 0
  end
  for index, selection in ipairs(selection_list or {}) do
    local slot_index = ToNumber(selection.SlotIndex) or index
    if slot_index >= 1 and max_team_member >= slot_index then
      local character_data = auto_fight_character_list and auto_fight_character_list[index] or nil
      inst_id_list[slot_index] = nil ~= character_data and character_data.inst_id or 0
      if nil ~= resolved_list and nil ~= resolved_list[index] then
        resolved_list[index].SlotIndex = slot_index
      end
    end
  end
  return inst_id_list
end

function s_MT_TmpTeamDebugGMUISystem:_RegisterTeamRoleCreatedCallback()
  self:_UnRegisterTeamRoleCreatedCallback()
  self.OnTeamRoleCreatedBindID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerStateFinish, self, self.OnAfterTeamAssembleDone)
end

function s_MT_TmpTeamDebugGMUISystem:_UnRegisterTeamRoleCreatedCallback()
  if self.OnTeamRoleCreatedBindID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnTeamRoleCreatedBindID)
    self.OnTeamRoleCreatedBindID = nil
  end
end

function s_MT_TmpTeamDebugGMUISystem:OnAfterTeamAssembleDone(StateType)
  if StateType ~= UE.ESPRoleState.TeamUp or not self.WaitLoadTeam then
    return
  end
  self:_UnRegisterTeamRoleCreatedCallback()
  self.WaitLoadTeam = false
  self:RefreshGMInfo("\230\181\139\232\175\149\233\152\159\228\188\141\229\136\135\230\141\162\229\174\140\230\136\144")
end

function s_MT_TmpTeamDebugGMUISystem:OnStartChallengeFromWidget()
  self:ApplySelection(self:_CollectSlotInputList())
end

function s_MT_TmpTeamDebugGMUISystem:ApplySelection(slot_input_list)
  if self.WaitLoadTeam then
    self:RefreshGMInfo("\230\181\139\232\175\149\233\152\159\228\188\141\229\136\135\230\141\162\228\184\173")
    return
  end
  if _SP.NetWork:IsNetMode() then
    self:RefreshGMInfo("\229\189\147\229\137\141\228\184\186\232\129\148\230\156\186/\231\189\145\231\187\156\230\168\161\229\188\143\239\188\140\230\151\160\230\179\149\229\136\135\230\141\162\230\181\139\232\175\149\233\152\159\228\188\141")
    return
  end
  local selection_list = self:_BuildSlotSelectionList(slot_input_list)
  if #selection_list <= 0 then
    self.ResolvedTeamList = nil
    self.LastAppliedInstIDList = nil
    self:RefreshGMInfo("\230\156\170\233\128\137\230\139\169\232\167\146\232\137\178")
    return
  end
  local TeamDataSystem = self:_GetTeamDataSystem()
  local AutoFightTeamSystem = self:_GetAutoFightTeamSystem()
  if nil == TeamDataSystem or nil == AutoFightTeamSystem then
    self:RefreshGMInfo("TeamData \230\136\150 AutoFightTeam \228\184\141\229\143\175\231\148\168")
    return
  end
  local auto_fight_character_list, resolved_list = AutoFightTeamSystem:AssembleDebugTeam(selection_list, TEAM_START_INST_ID)
  self.ResolvedTeamList = resolved_list
  if nil == auto_fight_character_list or #auto_fight_character_list <= 0 then
    self.LastAppliedInstIDList = nil
    self:RefreshGMInfo("\232\167\163\230\158\144Tmp\232\167\146\232\137\178\229\164\177\232\180\165")
    return
  end
  if #auto_fight_character_list ~= #selection_list then
    self.LastAppliedInstIDList = nil
    self:RefreshGMInfo("\232\167\163\230\158\144Tmp\232\167\146\232\137\178\228\184\141\229\174\140\230\149\180")
    return
  end
  local max_team_member = TeamDataSystem.MaxTeamMember or TEAM_SLOT_COUNT
  if max_team_member < TEAM_SLOT_COUNT then
    max_team_member = TEAM_SLOT_COUNT
  end
  if nil ~= TeamDataSystem.Debug_SetLocalTeamCharacterNum then
    TeamDataSystem:Debug_SetLocalTeamCharacterNum(max_team_member)
  end
  local inst_id_list = self:_BuildTeamInstIDList(auto_fight_character_list, max_team_member, selection_list, resolved_list)
  local team_index = TeamDataSystem:GetCurrentTeamID()
  if nil == team_index or team_index <= 0 then
    team_index = 1
  end
  local set_result = TeamDataSystem:SetTeamCharacterIDList(team_index, inst_id_list)
  if not set_result then
    self.LastAppliedInstIDList = nil
    self:RefreshGMInfo("\229\134\153\229\133\165\229\189\147\229\137\141\233\152\159\228\188\141\229\164\177\232\180\165")
    return
  end
  self.LastAppliedInstIDList = inst_id_list
  self.WaitLoadTeam = true
  self:_RegisterTeamRoleCreatedCallback()
  TeamDataSystem:OnRequestExitTeam()
  self:RefreshGMInfo("\230\181\139\232\175\149\233\152\159\228\188\141\229\136\135\230\141\162\228\184\173")
end

return s_MT_TmpTeamDebugGMUISystem
