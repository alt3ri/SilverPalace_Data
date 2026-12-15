local ge_OnUIClose = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideEvents/ge_ScriptBase")
local t_insert = table.insert

function ge_OnUIClose:OnInitialize()
  self._uiname_to_guides = {}
  self._pending_widgetname_to_guides = {}
end

function ge_OnUIClose:Subscribe(guideId, table_cfg)
  if not table_cfg then
    self:Error("ge_OnUIClose:Subscribe \231\188\186\229\176\145table_cfg\229\143\130\230\149\176")
    return
  end
  local _require_ui_name = table_cfg or ""
  if not self._uiname_to_guides[_require_ui_name] then
    self._uiname_to_guides[_require_ui_name] = {}
  end
  t_insert(self._uiname_to_guides[_require_ui_name], guideId)
  if self.isActive then
    if not self._pending_widgetname_to_guides[_require_ui_name] then
      self._pending_widgetname_to_guides[_require_ui_name] = {}
    end
    t_insert(self._pending_widgetname_to_guides[_require_ui_name], guideId)
  end
end

function ge_OnUIClose:UnSubscribe(guideId)
  for _, guide_id_tbl in pairs(self._uiname_to_guides) do
    for i, id in ipairs(guide_id_tbl) do
      if id == guideId then
        table.remove(guide_id_tbl, i)
        break
      end
    end
  end
  for _, guide_id_tbl in pairs(self._pending_widgetname_to_guides) do
    for i, id in ipairs(guide_id_tbl) do
      if id == guideId then
        table.remove(guide_id_tbl, i)
        break
      end
    end
  end
end

function ge_OnUIClose:OnActivate()
  self.Super.Super.OnActivate(self)
  if next(self._uiname_to_guides) == nil then
    self:Warning("\230\178\161\230\156\137\233\133\141\231\189\174\228\187\187\228\189\149\231\149\140\233\157\162\229\133\179\233\151\173\229\175\185\229\186\148\231\154\132\229\188\149\229\175\188\239\188\140\228\186\139\228\187\182\232\132\154\230\156\172\230\151\160\233\156\128\229\144\175\229\138\168")
    return
  end
  self:_BuildPendingWidgetNameToGuides()
  if nil == next(self._pending_widgetname_to_guides) then
    self:Warning("\230\178\161\230\156\137\230\137\190\229\136\176\228\187\187\228\189\149\231\149\140\233\157\162\229\133\179\233\151\173\229\175\185\229\186\148\231\154\132WidgetName\239\188\140\228\186\139\228\187\182\232\132\154\230\156\172\230\151\160\233\156\128\229\144\175\229\138\168")
    return
  end
  if _SP.UIManager then
    self._ui_close_handle = _SP.UIManager:RegisterListenOnWidgetClosed(self, self._OnUIClosed)
  end
end

function ge_OnUIClose:OnDeactivate()
  self.Super.Super.OnDeactivate(self)
  if _SP.UIManager and self._ui_close_handle then
    _SP.UIManager:UnRegisterListenOnWidgetClosed(self._ui_close_handle)
    self._ui_close_handle = nil
  end
  self._pending_widgetname_to_guides = {}
end

function ge_OnUIClose:_BuildPendingWidgetNameToGuides()
  self._pending_widgetname_to_guides = {}
  for ui_name, guide_id_tbl in pairs(self._uiname_to_guides) do
    if not self._pending_widgetname_to_guides[ui_name] then
      self._pending_widgetname_to_guides[ui_name] = {}
    end
    for _, guide_id in ipairs(guide_id_tbl) do
      t_insert(self._pending_widgetname_to_guides[ui_name], guide_id)
    end
  end
end

function ge_OnUIClose:_OnUIClosed(controllerID, WidgetName)
  if not self.isActive then
    return
  end
  local guide_id_tbl = self._pending_widgetname_to_guides[WidgetName]
  if not guide_id_tbl then
    return
  end
  for _, guide_id in ipairs(guide_id_tbl) do
    self:NotifyListeners(guide_id)
    self:Log(string.format("\231\149\140\233\157\162\229\133\179\233\151\173\239\188\154controllerID = %s WidgetName = %s guideid = %d", tostring(controllerID), tostring(WidgetName), guide_id))
  end
  self._pending_widgetname_to_guides[WidgetName] = nil
end

function ge_OnUIClose:Cleanup()
  self.Super.Super.Cleanup(self)
  self._uiname_to_guides = {}
  self._pending_widgetname_to_guides = {}
end

return ge_OnUIClose
