local lt_UT_UT_UnitTestSwitcherTool = {}
local Step = {
  "ClearSubModule",
  "UnInitializeSubModule",
  "ConstructSubModule",
  "InitNetworkData",
  "InitializeSubModule",
  "ActiveSubModule",
  "Finish"
}

function lt_UT_UT_UnitTestSwitcherTool:OnConstruct(CurrentSubModuleList, TargetSubModuleList, ParentSystem)
  self.CurrentSubModuleList = CurrentSubModuleList
  self.TargetSubModuleList = TargetSubModuleList
  self.WaitingList = _SP.DeclarationUtil.WaitingList()
  self.WaitingList:StartCheck()
  self.ParentSystem = ParentSystem
  self.MainModule = self.ParentSystem.ParentSubModule.MainModule
  self.CurrentStepIndex = 0
end

function lt_UT_UT_UnitTestSwitcherTool:OnCoreTick()
  if self.WaitingList ~= nil then
    self.WaitingList:CheckAndExecuteWaitingList()
  end
end

function lt_UT_UT_UnitTestSwitcherTool:BeginSwitch()
  self.CurrentStepIndex = 1
  if self.WaitingList ~= nil then
    self.WaitingList:UnBindCallBack()
  end
  self:DoCurrentStep()
end

function lt_UT_UT_UnitTestSwitcherTool:DoCurrentStep()
  local stepName = Step[self.CurrentStepIndex]
  if nil == stepName then
    return
  end
  local fn = self[stepName]
  if type(fn) == "function" then
    fn(self)
  else
    _SP.Logger.LogWarn("lt_UT_UT_UnitTestSwitcherTool:DoCurrentStep: method %s missing", tostring(stepName))
  end
end

function lt_UT_UT_UnitTestSwitcherTool:OnWaitingListOver()
  self.CurrentStepIndex = self.CurrentStepIndex + 1
  self:DoCurrentStep()
end

function lt_UT_UT_UnitTestSwitcherTool:ClearSubModule()
  self.WaitingList:UnBindCallBack()
  self.WaitingList:BindCallBack(self, self.OnWaitingListOver)
  for _, subModuleName in ipairs(self.CurrentSubModuleList or {}) do
    self.MainModule:ClearSubModule(subModuleName, self.WaitingList)
  end
  self.WaitingList:StartCheck()
end

function lt_UT_UT_UnitTestSwitcherTool:UnInitializeSubModule()
  self.WaitingList:UnBindCallBack()
  self.WaitingList:BindCallBack(self, self.OnWaitingListOver)
  for _, subModuleName in ipairs(self.CurrentSubModuleList or {}) do
    self.MainModule:UnInitializeSubModule(subModuleName, self.WaitingList)
  end
  self.WaitingList:StartCheck()
end

function lt_UT_UT_UnitTestSwitcherTool:ConstructSubModule()
  self.WaitingList:UnBindCallBack()
  self.WaitingList:BindCallBack(self, self.OnWaitingListOver)
  for _, subModuleName in ipairs(self.TargetSubModuleList or {}) do
    self.MainModule:ConstructSubModule(subModuleName, self.WaitingList)
  end
  self.WaitingList:StartCheck()
end

function lt_UT_UT_UnitTestSwitcherTool:InitNetworkData()
  self.WaitingList:UnBindCallBack()
  self.WaitingList:BindCallBack(self, self.OnWaitingListOver)
  for _, subModuleName in ipairs(self.TargetSubModuleList or {}) do
    self.MainModule:InitializeSubModuleNetworkData(subModuleName, self.WaitingList)
  end
  self.WaitingList:StartCheck()
end

function lt_UT_UT_UnitTestSwitcherTool:InitializeSubModule()
  self.WaitingList:UnBindCallBack()
  self.WaitingList:BindCallBack(self, self.OnWaitingListOver)
  for _, subModuleName in ipairs(self.TargetSubModuleList or {}) do
    self.MainModule:InitializeSubModule(subModuleName, self.WaitingList)
  end
  self.WaitingList:StartCheck()
end

function lt_UT_UT_UnitTestSwitcherTool:ActiveSubModule()
  self.WaitingList:UnBindCallBack()
  self.WaitingList:BindCallBack(self, self.OnWaitingListOver)
  for _, subModuleName in ipairs(self.TargetSubModuleList or {}) do
    self.MainModule:ActiveSubModule(subModuleName, self.WaitingList)
  end
  self.WaitingList:StartCheck()
end

function lt_UT_UT_UnitTestSwitcherTool:Finish()
  for _, subModuleName in ipairs(self.TargetSubModuleList or {}) do
    local SubModule = self.MainModule:GetSubModule(subModuleName)
    SubModule:DoTest()
  end
end

return lt_UT_UT_UnitTestSwitcherTool
