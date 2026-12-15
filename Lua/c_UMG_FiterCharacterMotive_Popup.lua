local c_UMG_FiterCharacterMotive_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_FiterCharacterMotive_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.checkBoxBinds = {}
  self.btnBinds = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text", 1000001004)
end

function c_UMG_FiterCharacterMotive_Popup:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_FiterCharacterMotive_Popup:OnShow()
  self.isChangeFilter = {}
  self.btnBinds = {}
  self.identityList = {}
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text", 1010700068)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", 1700000029)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1010700064)
  local IdentityTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_IdentityTable)
  local isBag = self.ParentSubModule:OnGetIsBag()
  local motiveFilterMap = {}
  if isBag then
    motiveFilterMap = self.PlayerDetailDataModule:GetBagMotiveFilterMap() or {}
  else
    local curInstID = self.ParentSubModule:OnGetCurInstID()
    motiveFilterMap = self.PlayerDetailDataModule:GetCharacterMotiveFilterMap(curInstID) or {}
  end
  for _, v in pairs(IdentityTable) do
    self.identityList[#self.identityList + 1] = v
    self.isChangeFilter[#self.isChangeFilter + 1] = false
  end
  if motiveFilterMap and _SP.SPUtil.CountTableNum(motiveFilterMap) > 0 then
    for k, v in pairs(motiveFilterMap) do
      self.isChangeFilter[k] = v
    end
  end
  self.bind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.WidgetBP.UniFallView:BP_SetListItems(#self.identityList)
end

function c_UMG_FiterCharacterMotive_Popup:OnEntryInitialized(DeleID, Index, Widget)
  if not Widget then
    return
  end
  Index = Index + 1
  if self.btnBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[Index].OnClicked)
  end
  self.btnBinds[Index] = {}
  local filterData = self.identityList[Index]
  if not filterData then
    _SP.Logger.LogError("c_UMG_FiterCharacterMotive_Popup C_IdentityTable data is nil Index:", Index)
    return
  end
  Widget:WBPSetState(0)
  self.btnBinds[Index].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnClickedButtonOption, Index, filterData.ID, Widget)
  if self.checkBoxBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.checkBoxBinds[Index])
  end
  self.checkBoxBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_CheckBox.ButtonClickedEvent, self, self.OnClickedButtonOption, Index, filterData.ID, Widget)
  Widget.Text_Filter:SetText(_SP.MultiLanguageManager:GetLanguageTransData(filterData.Name))
  self.IconLoader:LoadIcon(filterData.IconPath, self, self.OnLoadIcon, Widget)
  Widget.UMG_Common_CheckBox:WBPSetActive(self.isChangeFilter[Index])
end

function c_UMG_FiterCharacterMotive_Popup:OnLoadIcon(Image, Widget)
  if not Widget or not Image then
    return
  end
  Widget.Icon_Identity:SetBrushFromTexture(Image)
end

function c_UMG_FiterCharacterMotive_Popup:OnClickedButtonOption(DelegateID, Index, ID, Widget)
  if not Widget then
    return
  end
  self.isChangeFilter[Index] = not self.isChangeFilter[Index]
  Widget.UMG_Common_CheckBox:WBPSetActive(self.isChangeFilter[Index])
end

function c_UMG_FiterCharacterMotive_Popup:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_FiterCharacterMotive_Popup:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_FiterCharacterMotive_Popup:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  for i = 1, #self.isChangeFilter do
    self.isChangeFilter[i] = false
    local Widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(i - 1)
    if Widget then
      Widget.UMG_Common_CheckBox:WBPSetActive(false)
    end
  end
end

function c_UMG_FiterCharacterMotive_Popup:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  local filterIDs = {}
  for i = 1, #self.isChangeFilter do
    if self.isChangeFilter[i] then
      filterIDs[self.identityList[i].ID] = true
    end
  end
  local isBag = self.ParentSubModule:OnGetIsBag()
  if isBag then
    self.PlayerDetailDataModule:SetBagMotiveFilterMap(filterIDs)
  else
    local curInstID = self.ParentSubModule:OnGetCurInstID()
    self.PlayerDetailDataModule:SetCharacterMotiveFilterMap(curInstID, filterIDs)
  end
  local LuaObject = self.ParentSubModule:OnGetLuaObject()
  local Function = self.ParentSubModule:OnGetFunction()
  if Function and LuaObject then
    Function(LuaObject, filterIDs)
  end
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_FiterCharacterMotive_Popup:OnHidden()
  if _SP.SPUtil.CountTableNum(self.checkBoxBinds) >= 0 then
    for _, v in pairs(self.checkBoxBinds) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  if _SP.SPUtil.CountTableNum(self.btnBinds) >= 0 then
    for _, v in pairs(self.btnBinds) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v.OnClicked)
    end
  end
  self.LuaObject = nil
  self.btnBinds = {}
  if self.bind then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bind)
  end
  self.identityList = {}
  self.FocusIndex = nil
end

return c_UMG_FiterCharacterMotive_Popup
