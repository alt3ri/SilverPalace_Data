local s_UT_UT_UnitTestSubModuleSwitcher = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_UT_UT_UnitTestSubModuleSwitcher:OnConstruct(waitingList)
  _SP.Logger.LogWithGFrameNumber("s_UT_UT_UnitTestSubModuleSwitcher:OnConstruct")
end

function s_UT_UT_UnitTestSubModuleSwitcher:OnInitialize(waitingList)
end

function s_UT_UT_UnitTestSubModuleSwitcher:StartSwitch(TargetSubModuleList)
  if self.CurrentSwitcher == nil or self.CurrentSwitcher.CurrentStepIndex >= 6 then
    self.CurrentSubModuleList = self.CurrentSubModuleList or {}
    self.CurrentSwitcher = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_UnitTest/ModuleSystem/lt_UT_UT_UnitTestSwitcherTool").New(self.CurrentSubModuleList, TargetSubModuleList, self)
    self.CurrentSwitcher:BeginSwitch()
    self.CurrentSubModuleList = TargetSubModuleList
  end
end

function s_UT_UT_UnitTestSubModuleSwitcher:OnCoreTick()
  if self.CurrentSwitcher ~= nil then
    self.CurrentSwitcher:OnCoreTick()
  end
end

function s_UT_UT_UnitTestSubModuleSwitcher:OnInitializeNetworkData(waitingList)
end

function s_UT_UT_UnitTestSubModuleSwitcher:OnActive()
end

function s_UT_UT_UnitTestSubModuleSwitcher:OnClear(waitingList)
end

function s_UT_UT_UnitTestSubModuleSwitcher:OnUnInitialize()
end

return s_UT_UT_UnitTestSubModuleSwitcher
