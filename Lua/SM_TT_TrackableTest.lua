local SM_TT_TrackableTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_TT_TrackableTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_TrackableTest/SM_TT_TrackableTest/SMC_TT_TrackableTest"):New()
SM_TT_TrackableTest.SystemListConfig = _SP.MakeClass("Module/MainModule_TrackableTest/SM_TT_TrackableTest/SL_TT_TrackableTest"):New()

function SM_TT_TrackableTest:NeedAutoTickSystem()
  return true
end

function SM_TT_TrackableTest:StartTest()
  return self.SubSystems.TrackableTestSystem:StartTest()
end

function SM_TT_TrackableTest:StopTest()
  self.SubSystems.TrackableTestSystem:StopTest()
end

function SM_TT_TrackableTest:RestartTest()
  return self.SubSystems.TrackableTestSystem:RestartTest()
end

function SM_TT_TrackableTest:RechallengeTest()
  return self.SubSystems.TrackableTestSystem:RechallengeTest()
end

function SM_TT_TrackableTest:DumpState()
  return self.SubSystems.TrackableTestSystem:DumpState()
end

return SM_TT_TrackableTest
