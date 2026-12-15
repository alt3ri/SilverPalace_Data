local s_DT_DTUI_EntranceUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_DT_DTUI_EntranceUI:OnConstruct()
end

function s_DT_DTUI_EntranceUI:OnInitialize()
  self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.DTUI_Entrance,
    WidgetName = "UMG_DungeonTestUI_Entrance"
  })
  self._character_id_list = {}
  local C_CharacterTmpGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterTmpGroupTable)
  if nil ~= C_CharacterTmpGroupTable then
    for _, row in pairs(C_CharacterTmpGroupTable) do
      if nil ~= row.CharacterGroupID and row.CharacterGroupID > 0 and nil == _SP.FindValueKeyInTbl(self._character_id_list, row.CharacterGroupID) then
        self._character_id_list[#self._character_id_list + 1] = row.CharacterGroupID
      end
    end
    table.sort(self._character_id_list)
  end
  self._dungeon_data_list = {}
  local C_TmpDungeonsSummaryTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TmpDungeonsSummaryTable)
  if nil ~= C_TmpDungeonsSummaryTable then
    for _, row in pairs(C_TmpDungeonsSummaryTable) do
      self._dungeon_data_list[#self._dungeon_data_list + 1] = {
        id = row.ID,
        title = row.DisplayName
      }
    end
    table.sort(self._dungeon_data_list, function(left, right)
      return left.id < right.id
    end)
  end
end

function s_DT_DTUI_EntranceUI:OnUnInitialize()
end

function s_DT_DTUI_EntranceUI:OnSystemFunctionActive(Params, SystemFunctionType)
  self._phase = Params.ActiveParams.DungeonTestUI_Entrance
  s_DT_DTUI_EntranceUI.Super.OnSystemFunctionActive(self, Params, SystemFunctionType)
end

function s_DT_DTUI_EntranceUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self._phase = nil
  s_DT_DTUI_EntranceUI.Super.OnSystemFunctionDeActive(self, Params, SystemFunctionType)
end

function s_DT_DTUI_EntranceUI:GetCharacterIDList()
  return self._character_id_list
end

function s_DT_DTUI_EntranceUI:GetDungeonDataList()
  return self._dungeon_data_list
end

function s_DT_DTUI_EntranceUI:OnDungeonConfirm(dungeon_id, team_member_list)
  if self._phase == nil then
    _SP.UIManager:ShowErrorPanel("s_DT_DTUI_EntranceUI:OnDungeonConfirm: Phase not found", debug.traceback())
    return false
  end
  return self._phase:OnDungeonConfirm(dungeon_id, team_member_list)
end

return s_DT_DTUI_EntranceUI
