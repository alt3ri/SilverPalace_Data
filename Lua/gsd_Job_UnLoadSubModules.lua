local gsd_Job_UnLoadSubModules = _SP.MakeClass("Module/CommonSubModule/SubModule_GameplaySystemDispatcher/Jobs/gsd_Job_Base")

function gsd_Job_UnLoadSubModules:OnConstruct(sub_module_names, source)
  self._is_finish = false
  self._sub_module_name_list = sub_module_names
  self._sub_module_map = {}
  local current_main_module = _SP.ModuleManager.CurrentModule
  for _, sub_module_name in ipairs(sub_module_names) do
    self._sub_module_map[sub_module_name] = current_main_module:IsSubModuleStable(sub_module_name)
  end
  self._bind_id = current_main_module:RegisterSubModuleUnLoadFinishDelegate(self, self._OnSubModuleUnLoadFinish)
  if not current_main_module:UnLoadSubModules(sub_module_names, source) then
    self._is_finish = true
  end
end

function gsd_Job_UnLoadSubModules:IsFinished()
  return self._is_finish
end

function gsd_Job_UnLoadSubModules:OnUnInitialize()
  if self._bind_id ~= nil then
    _SP.ModuleManager.CurrentModule:UnRegisterSubModuleUnLoadFinishDelegate(self._bind_id)
    self._bind_id = nil
  end
end

function gsd_Job_UnLoadSubModules:_OnSubModuleUnLoadFinish(sub_module_name)
  if self._sub_module_map[sub_module_name] == nil then
    return
  end
  _SP.Logger.LogWithGFrameNumber("gsd_Job_LoadSubModules:_OnSubModuleUnLoadFinish: %s", sub_module_name)
  self._sub_module_map[sub_module_name] = false
  for _, is_loaded in pairs(self._sub_module_map) do
    if is_loaded then
      return
    end
  end
  self._is_finish = true
end

function gsd_Job_UnLoadSubModules:GetShowString()
  return string.format("UnLoadSubModules(%s)", table.concat(self._sub_module_name_list, ", "))
end

return gsd_Job_UnLoadSubModules
