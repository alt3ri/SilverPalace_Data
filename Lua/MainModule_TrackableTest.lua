local MainModule_TrackableTest = _SP.MakeClass("Module/MainModule_BigWorld/MainModule_BigWorld")
MainModule_TrackableTest.MainModuleConfig = _SP.MakeClass("Module/MainModule_TrackableTest/MainModuleConfig_TrackableTest"):New()
MainModule_TrackableTest.SubModuleListConfig = _SP.MakeClass("Module/MainModule_TrackableTest/SubModuleList_TrackableTest"):New()

function MainModule_TrackableTest:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_TrackableTest:OnInitialize(FromModule, ToModule)
  MainModule_TrackableTest.Super.OnInitialize(self, FromModule, ToModule)
end

function MainModule_TrackableTest:StartTrackableTest()
  local TestModule = self:GetSubModule("TrackableTest")
  return TestModule and TestModule:StartTest() or false
end

function MainModule_TrackableTest:StopTrackableTest()
  local TestModule = self:GetSubModule("TrackableTest")
  if TestModule then
    TestModule:StopTest()
  end
end

function MainModule_TrackableTest:RestartTrackableTest()
  local TestModule = self:GetSubModule("TrackableTest")
  return TestModule and TestModule:RestartTest() or false
end

function MainModule_TrackableTest:RechallengeTrackableTest()
  local TestModule = self:GetSubModule("TrackableTest")
  return TestModule and TestModule:RechallengeTest() or false
end

function MainModule_TrackableTest:DumpTrackableTestState()
  local TestModule = self:GetSubModule("TrackableTest")
  return TestModule and TestModule:DumpState() or nil
end

return MainModule_TrackableTest
