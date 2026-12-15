local lt_Common_TaskSystem_Action_StartBattleInStory = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_StartBattleInStory:OnConstruct_CallFromBase(ActionConfig, ...)
end

function lt_Common_TaskSystem_Action_StartBattleInStory:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_StartBattleInStory:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_StartBattleInStory:StartAction_CallFromBase(...)
  local StoryModule = _SP.ModuleManager:GetSubModule("Story")
  if nil ~= StoryModule then
    _SP.Logger.LogWithGFrameNumber("lt_Common_TaskSystem_Action_StartBattleInStory:StartAction_CallFromBase, Start BattleArea")
    StoryModule:StartBattle()
  end
  self:OnActionEnd_Base()
end

return lt_Common_TaskSystem_Action_StartBattleInStory
