local s_DT_DTUI_VictoryUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_DT_DTUI_VictoryUI:OnConstruct()
end

function s_DT_DTUI_VictoryUI:OnInitialize()
  self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.DTUI_Victory,
    WidgetName = "UMG_DungeonTestUI_Victory"
  })
end

function s_DT_DTUI_VictoryUI:OnUnInitialize()
end

function s_DT_DTUI_VictoryUI:OnSystemFunctionActive(Params, SystemFunctionType)
  self._phase = Params.ActiveParams.DungeonTestUI_Victory
  s_DT_DTUI_VictoryUI.Super.OnSystemFunctionActive(self, Params, SystemFunctionType)
end

function s_DT_DTUI_VictoryUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self._phase = nil
  s_DT_DTUI_VictoryUI.Super.OnSystemFunctionDeActive(self, Params, SystemFunctionType)
end

function s_DT_DTUI_VictoryUI:OnRestart()
  if self._phase == nil then
    _SP.UIManager:ShowErrorPanel("s_DT_DTUI_VictoryUI:OnRestart: Phase not found", debug.traceback())
    return false
  end
  return self._phase:OnRestart()
end

function s_DT_DTUI_VictoryUI:OnSelectDungeon()
  if self._phase == nil then
    _SP.UIManager:ShowErrorPanel("s_DT_DTUI_VictoryUI:OnSelectDungeon: Phase not found", debug.traceback())
    return false
  end
  return self._phase:OnSelectDungeon()
end

return s_DT_DTUI_VictoryUI
