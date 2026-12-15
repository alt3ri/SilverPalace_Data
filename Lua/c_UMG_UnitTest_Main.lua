local c_UMG_UnitTest_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_UnitTest_Main:OnInitialize()
  local Config = self.ParentSubModule.MainModule.SubModuleListConfig
  local UnitTestList = {}
  for k, v in pairs(Config.value) do
    if v.SubModuleGroup == "UnitTest" then
      table.insert(UnitTestList, v)
    end
  end
  self.ShowSubModuleGroup = UnitTestList
  _SP.SPUtil.ShowMouseCursor(true, "c_UMG_UnitTest_Main")
  self.BindIDTbl = {}
end

function c_UMG_UnitTest_Main:OnUnInitialize()
end

function c_UMG_UnitTest_Main:OnShow()
  self.ItemInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_UnitTest.BP_OnEntryInitialized, self, self.OnItemEntryInitialized)
  self.ItemReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_UnitTest.BP_OnEntryReleased, self, self.OnItemEntryReleased)
  self.WidgetBP.UniFallView_UnitTest:BP_SetListItems(#self.ShowSubModuleGroup)
end

function c_UMG_UnitTest_Main:OnItemEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if self.BindIDTbl[Index] ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindIDTbl[Index])
    self.BindIDTbl[Index] = nil
  end
  self.BindIDTbl[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Clicked.OnClicked, self, self.OnEntryItemClicked, Index)
  local Info = self.ShowSubModuleGroup[Index]
  Widget.TextBlock_Text:SetText(Info.SubModuleName)
end

function c_UMG_UnitTest_Main:OnItemEntryReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.BindIDTbl[Index] ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindIDTbl[Index])
    self.BindIDTbl[Index] = nil
  end
end

function c_UMG_UnitTest_Main:OnEntryItemClicked(DelegateID, Index)
  local Info = self.ShowSubModuleGroup[Index]
  self.ParentSubModule:GetSubModuleSystem("UnitTestSubModuleSwitcher"):StartSwitch({
    Info.SubModuleName
  })
  self.ParentSubModule:CloseWidget("UMG_UnitTest_Main")
end

function c_UMG_UnitTest_Main:OnHidden()
end

return c_UMG_UnitTest_Main
