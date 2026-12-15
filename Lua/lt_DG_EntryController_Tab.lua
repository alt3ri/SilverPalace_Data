local lt_DG_EntryController_Tab = _SP.MakeClass("Module/CommonSubModule/SubModule_DetectiveGuide/Controller/EntryController/lt_DG_EntryController_Base")

function lt_DG_EntryController_Tab:OnConstruct_Extend(AbyssID)
  self.AbyssID = AbyssID
  self.RedTimeInSeconds = 86400
  self.AbyssSystem = self.ParentController.AbyssSystem
  self.AbyssUIConfig = self.AbyssSystem:GetAbyssUIConfigByAbyssID(AbyssID)
  self.RewardItemHandleList = {}
  self.RewardEntryHandleMap = {}
  self.ImageHandleList = {}
  self.HandleList = {}
  self:InitData()
end

function lt_DG_EntryController_Tab:OnDestruct_Extend()
end

function lt_DG_EntryController_Tab:BindDelegate()
  self.HandleList[#self.HandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryInitialized, self, self.OnEntryInitialized_Reward)
  self.HandleList[#self.HandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryReleased, self, self.OnEntryReleased_Reward)
  self.HandleList[#self.HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Transport.Btn_ClickArea.OnClicked, self, self.OnButtonClicked_Btn_ClickArea)
end

function lt_DG_EntryController_Tab:UnBindDelegate()
  for _, Handle in pairs(self.HandleList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(Handle)
  end
  self.HandleList = {}
end

function lt_DG_EntryController_Tab:InitView()
end

return lt_DG_EntryController_Tab
