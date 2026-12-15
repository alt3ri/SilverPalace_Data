local SM_GUT_DataDriver = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_GUT_DataDriver.SubModuleConfig = _SP.MakeClass("Module/MainModule_GuideUnitTest/SM_GUT_DataDriver/SMC_GUT_DataDriver"):New()
SM_GUT_DataDriver.SystemListConfig = _SP.MakeClass("Module/MainModule_GuideUnitTest/SM_GUT_DataDriver/SL_GUT_DataDriver"):New()

function SM_GUT_DataDriver:OnConstruct(MainModuleConfig)
  self.QuestMain_List_Table = nil
  self.QuestMain_Steps_Table = nil
  self.QuestMain_Actions_Table = nil
end

function SM_GUT_DataDriver:OnInitialize(MainModuleConfig)
  self.QuestMain_List_Table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TasksList_QuestMain)
  self.QuestMain_Steps_Table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TaskSteps_QuestMain)
  self.QuestMain_Actions_Table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TaskActions_QuestMain)
end

function SM_GUT_DataDriver:OnUnInitialize()
end

function SM_GUT_DataDriver:NeedAutoTickSystem()
  return false
end

function SM_GUT_DataDriver:StartGuide(GuideID)
  _SP.Logger.Log("SM_GUT_DataDriver:StartGuide GuideID :", GuideID)
  self:GetSubModuleSystem("SubSystem"):StartGuide(GuideID)
end

function SM_GUT_DataDriver:StopGuide()
  self:GetSubModuleSystem("SubSystem"):StopGuide()
end

function SM_GUT_DataDriver:StartTaskGuide(TaskID, SingleStep)
  _SP.Logger.Log("SM_GUT_DataDriver:StartTaskGuide TaskID :", TaskID)
  if SingleStep then
    self:_startGuideSingleStep(TaskID)
  else
    local quest_main_config = self.QuestMain_List_Table[TaskID]
    if not quest_main_config then
      _SP.Logger.LogError("SM_GUT_DataDriver:StartTaskGuide Invalid TaskID:", TaskID)
      return
    end
    for _, step_id in pairs(quest_main_config.steps) do
      self:_startGuideSingleStep(step_id)
    end
  end
end

function SM_GUT_DataDriver:_startGuideSingleStep(TaskID)
  local dd_subsystem = self:GetSubModuleSystem("SubSystem")
  local step_config = self.QuestMain_Steps_Table[TaskID]
  if not step_config then
    _SP.Logger.LogError("SM_GUT_DataDriver:StartTaskGuide Invalid TaskID:", TaskID)
    return
  end
  local actions = step_config.actions
  for _, action in ipairs(actions) do
    local action_config = self.QuestMain_Actions_Table[action]
    if not action_config then
      _SP.Logger.LogError("SM_GUT_DataDriver:StartTaskGuide Invalid ActionID:", action)
      return
    end
    local target_type = action_config.target_type
    if 16 == target_type or 35 == target_type then
      local guide_id = action_config.client_param1
      dd_subsystem:StartGuide(guide_id, true)
    end
  end
  if not step_config.post_id then
    return
  end
  for _, post_id in ipairs(step_config.post_id) do
    local action_config = self.QuestMain_Actions_Table[post_id]
    if not action_config then
      _SP.Logger.LogError("SM_GUT_DataDriver:StartTaskGuide Invalid ActionID:", post_id)
      return
    end
    local target_type = action_config.target_type
    if 16 == target_type or 35 == target_type then
      local guide_id = action_config.client_param1
      dd_subsystem:StartGuide(guide_id, true)
    end
  end
end

function SM_GUT_DataDriver:StopAllGuide()
  self:GetSubModuleSystem("SubSystem"):StopAllGuide()
end

return SM_GUT_DataDriver
