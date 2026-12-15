local lt_Common_TaskSystem_Action_ReqEnterDungeon = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_ReqEnterDungeon:OnConstruct_CallFromBase(ActionConfig)
  if not ActionConfig then
    self:LevelActionLog("lt_Common_TaskSystem_Action_ReqEnterDungeon:OnConstruct_CallFromBase ActionConfig is nil")
    return
  end
  if ActionConfig.client_param1 == nil or ActionConfig.client_param1 == "" then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_ReqEnterDungeon:OnConstruct_CallFromBase ActionConfig client_param1 is nil")
    return
  end
  self.DungeonID = tonumber(ActionConfig.client_param1)
  self:LevelActionLog("lt_Common_TaskSystem_Action_ReqEnterDungeon:OnConstruct_CallFromBase DungeonID : %d", self.DungeonID)
end

function lt_Common_TaskSystem_Action_ReqEnterDungeon:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_ReqEnterDungeon:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_ReqEnterDungeon:StartAction_CallFromBase()
  if self.DungeonID then
    local RepeatableDungeonSystem = _SP.ModuleManager:GetSubModule("RepeatableDungeonSystem")
    if RepeatableDungeonSystem then
      RepeatableDungeonSystem:ReqEnterDungeon(self.DungeonID)
    end
  end
end

function lt_Common_TaskSystem_Action_ReqEnterDungeon:OnUnInitialize_CallFromBase()
end

return lt_Common_TaskSystem_Action_ReqEnterDungeon
