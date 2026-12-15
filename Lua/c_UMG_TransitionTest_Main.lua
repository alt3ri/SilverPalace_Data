local c_UMG_TransitionTest_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_TransitionTest_Main:OnInitialize()
  self.BindIDTbl = {}
  self.TestCaseList = {}
end

function c_UMG_TransitionTest_Main:OnUnInitialize()
  self:_CleanupTransitionTests()
  self.BindIDTbl = {}
end

function c_UMG_TransitionTest_Main:OnShow()
  _SP.SPUtil.ShowMouseCursor(true, "c_UMG_TransitionTest_Main")
  local TestSystem = self:_GetTransitionTestSystem()
  if nil ~= TestSystem then
    self.TestCaseList = TestSystem:GetTestCaseList()
  else
    self.TestCaseList = {}
    _SP.Logger.LogWarn("c_UMG_TransitionTest_Main:OnShow TransitionTestSystem not found")
  end
  self.ItemInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_UnitTest.BP_OnEntryInitialized, self, self.OnItemEntryInitialized)
  self.ItemReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_UnitTest.BP_OnEntryReleased, self, self.OnItemEntryReleased)
  self.WidgetBP.UniFallView_UnitTest:BP_SetListItems(#self.TestCaseList)
end

function c_UMG_TransitionTest_Main:OnHidden()
  self:_CleanupTransitionTests()
  if self.ItemInitHandle ~= nil then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemInitHandle)
    self.ItemInitHandle = nil
  end
  if nil ~= self.ItemReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemReleasedHandle)
    self.ItemReleasedHandle = nil
  end
end

function c_UMG_TransitionTest_Main:_GetTransitionTestSystem()
  if self.ParentSubModule == nil then
    return nil
  end
  return self.ParentSubModule:GetSubModuleSystem("TransitionTestSystem")
end

function c_UMG_TransitionTest_Main:_GetFocusTargetWidget()
  if self.WidgetBP == nil then
    return nil
  end
  return self.WidgetBP.UniFallView_UnitTest
end

function c_UMG_TransitionTest_Main:_CleanupTransitionTests()
  local TestSystem = self:_GetTransitionTestSystem()
  if nil ~= TestSystem then
    TestSystem:CleanupAll()
  end
end

function c_UMG_TransitionTest_Main:OnItemEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if self.BindIDTbl[Index] ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindIDTbl[Index])
    self.BindIDTbl[Index] = nil
  end
  self.BindIDTbl[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Clicked.OnClicked, self, self.OnEntryItemClicked, Index)
  local CaseInfo = self.TestCaseList[Index]
  if nil ~= CaseInfo and nil ~= Widget.TextBlock_Text then
    Widget.TextBlock_Text:SetText(CaseInfo.DisplayName)
  end
end

function c_UMG_TransitionTest_Main:OnItemEntryReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.BindIDTbl[Index] ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindIDTbl[Index])
    self.BindIDTbl[Index] = nil
  end
end

function c_UMG_TransitionTest_Main:OnEntryItemClicked(DelegateID, Index)
  local CaseInfo = self.TestCaseList[Index]
  if nil == CaseInfo then
    _SP.Logger.LogWarn("c_UMG_TransitionTest_Main:OnEntryItemClicked invalid Index=%s", tostring(Index))
    return
  end
  local TestSystem = self:_GetTransitionTestSystem()
  if nil == TestSystem then
    _SP.Logger.LogWarn("c_UMG_TransitionTest_Main:OnEntryItemClicked TransitionTestSystem not found")
    return
  end
  TestSystem:RunTestCase(CaseInfo.CaseId, self:_GetFocusTargetWidget())
end

return c_UMG_TransitionTest_Main
