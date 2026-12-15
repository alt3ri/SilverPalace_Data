local c_UMG_WP_WPRT_Bless = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_WPRT_Bless:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Tips_Text_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tips_WidgetSwitcher_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Continue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.Tips_Text_Tip_Text = ""
  self.WidgetBinding.Text_Continue_Text = ""
  self.WidgetBinding.Tips_WidgetSwitcher_Icon_ActiveWidgetIndex = 1
  self:SetWidgetLuaBindingLocalizedText("Tips_Text_Tip_Text", 1910000009)
  self:SetWidgetLuaBindingLocalizedText("Text_Continue_Text", 1910000010)
  self.DataInfoList = {}
  self.ConfirmClickInterval = 0.25
  self.LastContinueClickTime = nil
  self.PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  self.MainSystem = self:GetSubModuleSystem("Main")
  self.OnEntryInitializedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.OnEntryReleasedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryReleased, self, self.OnEntryReleased)
end

function c_UMG_WP_WPRT_Bless:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnEntryInitializedHandle)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnEntryReleasedHandle)
  self:ClearDataInfoList()
end

function c_UMG_WP_WPRT_Bless:OnShow()
  _SP.UIManager:SwitchFocus(self.WidgetBP)
end

function c_UMG_WP_WPRT_Bless:OnHidden()
end

function c_UMG_WP_WPRT_Bless:Open(DataIDList)
  self:ClearDataInfoList()
  for _, DataID in pairs(DataIDList) do
    local DataInfo = {ID = DataID, EntryController = nil}
    self.DataInfoList[#self.DataInfoList + 1] = DataInfo
  end
  self:InitView()
end

function c_UMG_WP_WPRT_Bless:Close()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_WP_WPRT_Bless:InitView()
  self.WidgetBP.UniFallView:BP_ResetItems(#self.DataInfoList)
end

function c_UMG_WP_WPRT_Bless:ClearDataInfoList()
  for _, DataInfo in pairs(self.DataInfoList) do
    if DataInfo.EntryController then
      DataInfo.EntryController:Release()
      DataInfo.EntryController = nil
    end
  end
  self.DataInfoList = {}
end

function c_UMG_WP_WPRT_Bless:OnEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  local DataInfo = self.DataInfoList[Index]
  if not DataInfo then
    return
  end
  if self.PlatformUIModule then
    local EntryController = self.PlatformUIModule:GetWidgetController("WantedPoster_BlessCard", Widget, DataInfo.ID)
    if EntryController then
      DataInfo.EntryController = EntryController
    end
  end
end

function c_UMG_WP_WPRT_Bless:OnEntryReleased(DelegateID, Index, Widget)
  Index = Index + 1
  local DataInfo = self.DataInfoList[Index]
  if not DataInfo then
    return
  end
  if DataInfo.EntryController then
    DataInfo.EntryController:Release()
    DataInfo.EntryController = nil
  end
end

function c_UMG_WP_WPRT_Bless:BindEvent_Btn_Continue_OnClicked()
  local CurTime = os.clock()
  if self.LastContinueClickTime and CurTime - self.LastContinueClickTime < self.ConfirmClickInterval then
    return
  end
  self.LastContinueClickTime = CurTime
  self.MainSystem:EndShowRewardList()
end

return c_UMG_WP_WPRT_Bless
