local lt_Common_TaskSystem_Action_StartBattleGuide = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_StartBattleGuide:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_StartBattleGuide:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_StartBattleGuide:OnConstruct_CallFromBase Error client_param1")
    return
  end
  self.GuideID = math.floor(tonumber(ActionConfig.client_param1))
end

function lt_Common_TaskSystem_Action_StartBattleGuide:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_StartBattleGuide:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_StartBattleGuide:StartAction_CallFromBase(...)
  local BattleGuideModule = self.ParentSystem:GetOtherSubModule("FightGuide")
  if nil == BattleGuideModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_StartBattleGuide:StartLoading_CallFromBase BattleGuideModule is nil")
    return
  end
  self:LevelActionLog("lt_Common_TaskSystem_Action_StartBattleGuide:StartAction_CallFromBase GuideID : %s", tostring(self.GuideID))
  BattleGuideModule:StartGuide(self.GuideID)
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_StartBattleGuide:OnBattleGuideStop()
  local BattleGuideModule = self.ParentSystem:GetOtherSubModule("FightGuide")
  if nil == BattleGuideModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_StartBattleGuide:OnBattleGuideStop BattleGuideModule is nil")
    return
  end
  self:LevelActionLog("lt_Common_TaskSystem_Action_StartBattleGuide:OnBattleGuideStop")
  BattleGuideModule:UnRegisterGuideEndDelegate(self.BindID_BattleGuideStopDelegate)
  self:OnActionEnd_Base()
end

return lt_Common_TaskSystem_Action_StartBattleGuide
