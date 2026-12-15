local s_CSM_HBSUI_HomesteadButlerSkillUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_HBSUI_HomesteadButlerSkillUI:OnConstruct(waitingList)
end

function s_CSM_HBSUI_HomesteadButlerSkillUI:OnInitialize(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.HomesteadButlerSkillUI,
    AudioID = 0
  })
end

function s_CSM_HBSUI_HomesteadButlerSkillUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_HBSUI_HomesteadButlerSkillUI:OnActive()
end

function s_CSM_HBSUI_HomesteadButlerSkillUI:OnClear(waitingList)
end

function s_CSM_HBSUI_HomesteadButlerSkillUI:OnUnInitialize()
end

function s_CSM_HBSUI_HomesteadButlerSkillUI:OnSystemFunctionActive(Params)
  self.HouseID = nil
  self.DefaultSelectSkillGroup = nil
  self.SwitcherHandle = Params.SwitcherHandle
  if Params.ActiveParams and Params.ActiveParams.SM_Common_HomesteadButler then
    self.HouseID = Params.ActiveParams.SM_Common_HomesteadButler.HouseID
    self.DefaultSelectSkillGroup = Params.ActiveParams.SM_Common_HomesteadButler.SkillGroupID
  end
  if _SP.SystemFunctionController:IsGroupJumpingBack("HomesteadButlerSkillUI") then
    self.DefaultSelectSkillGroup = self.LastSelectSkillGroup
  end
  self.ViewModel:OpenWidget("UMG_RealtySystem_ButlerSkills_Main")
end

function s_CSM_HBSUI_HomesteadButlerSkillUI:OnSystemFunctionDeActive(Params)
  self.ViewModel:CloseWidget("UMG_RealtySystem_ButlerSkills_Main")
end

function s_CSM_HBSUI_HomesteadButlerSkillUI:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

return s_CSM_HBSUI_HomesteadButlerSkillUI
