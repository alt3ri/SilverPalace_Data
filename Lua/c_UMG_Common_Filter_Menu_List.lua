local c_UMG_Common_Filter_Menu_List = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

local function IsGamepadInput()
  return 2 == _SP.GameSettingSystem:GetCurrentInputDevice()
end

function c_UMG_Common_Filter_Menu_List:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.Data = nil
  self.btnSortBinds = {}
  self.btnSortCheckboxBinds = {}
  self.bindInitSort = nil
  self.bindReleaseSort = nil
  self.bindListFinish = nil
end

function c_UMG_Common_Filter_Menu_List:OnUnInitialize()
  self:ClearEntryBind()
  self.Data = nil
end

function c_UMG_Common_Filter_Menu_List:OnShow()
  self:TrySwitchFocusToMenu()
end

function c_UMG_Common_Filter_Menu_List:OnHidden()
end

function c_UMG_Common_Filter_Menu_List:SetShowData(...)
  local data = (...)
  if type(data) ~= "table" then
    _SP.Logger.LogWarn(string.format("[c_UMG_Common_Filter_Menu_List:SetShowData] invalid data"))
    return
  end
  self.Data = data
  self:NormalizeSelectedOption()
  if "table" ~= type(self.Data.OptionList) then
    _SP.Logger.LogWarn("[c_UMG_Common_Filter_Menu_List:SetShowData] self.Data.OptionList invalid")
    self.Data.OptionList = {}
  end
  local SortList = self.WidgetBP and self.WidgetBP.List_Option
  if not SortList then
    _SP.Logger.LogWarn(string.format("[c_UMG_Common_Filter_Menu_List:SetShowData] List_Option missing"))
    return
  end
  self:ClearEntryBind()
  SortList:ClearItems()
  self.bindInitSort = _SP.DelegateEntry:RegisterEntryInitializedDelegate(SortList.BP_OnEntryInitialized, self, self.OnEntrySortInitialized)
  self.bindReleaseSort = _SP.DelegateEntry:RegisterEntryInitializedDelegate(SortList.BP_OnEntryReleased, self, self.OnEntrySortReleased)
  self.bindListFinish = _SP.DelegateEntry:RegisterMulticastCPPDelegate(SortList.BP_OnListInitFinished, self, self.OnListInitFinished)
  SortList:BP_SetListItems(#self.Data.OptionList)
end

function c_UMG_Common_Filter_Menu_List:NormalizeSelectedOption()
  local Data = self.Data
  if type(Data) ~= "table" then
    return
  end
  local OptionList = Data.OptionList
  if type(OptionList) ~= "table" or #OptionList <= 0 then
    return
  end
  for _, Option in ipairs(OptionList) do
    if Option and Option.ID == Data.SelectedID then
      return
    end
  end
  local First = OptionList[1]
  if First and First.ID ~= nil then
    Data.SelectedID = First.ID
  end
end

function c_UMG_Common_Filter_Menu_List:GetDefaultSelectedIndex()
  local OptionList = self.Data and self.Data.OptionList
  local SelectedID = self.Data and self.Data.SelectedID
  if type(OptionList) ~= "table" then
    return 1
  end
  for Index, Option in ipairs(OptionList) do
    if Option and Option.ID == SelectedID then
      return Index
    end
  end
  return 1
end

function c_UMG_Common_Filter_Menu_List:TrySwitchFocusToMenu()
  if not IsGamepadInput() then
    return
  end
  local SortList = self.WidgetBP and self.WidgetBP.List_Option
  if not SortList then
    if self.WidgetBP then
      _SP.UIManager:SwitchFocus(self.WidgetBP)
    end
    return
  end
  local Index = self:GetDefaultSelectedIndex()
  if SortList.BP_SetSelectedItem then
    SortList:BP_SetSelectedItem(Index - 1)
  end
  _SP.UIManager:SwitchFocus(SortList)
end

function c_UMG_Common_Filter_Menu_List:OnListInitFinished()
  self:TrySwitchFocusToMenu()
end

function c_UMG_Common_Filter_Menu_List:ClearEntryBind()
  for _, BindID in pairs(self.btnSortBinds or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
  end
  self.btnSortBinds = {}
  for _, BindID in pairs(self.btnSortCheckboxBinds or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
  end
  self.btnSortCheckboxBinds = {}
  if self.bindInitSort then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindInitSort)
    self.bindInitSort = nil
  end
  if self.bindReleaseSort then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindReleaseSort)
    self.bindReleaseSort = nil
  end
  if self.bindListFinish then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindListFinish)
    self.bindListFinish = nil
  end
end

function c_UMG_Common_Filter_Menu_List:CloseFloatingWindow()
  local GFP = self:GetOtherSubModule("GlobalFloatingPrompt")
  if GFP then
    GFP:CloseFloatingWindow()
  end
end

function c_UMG_Common_Filter_Menu_List:OnEntrySortInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  local Option = self.Data and self.Data.OptionList and self.Data.OptionList[Index]
  if not Option or not Widget then
    return
  end
  local SelectedID = self.Data.SelectedID
  local bSelected = Option.ID == SelectedID
  local OptionID = Option.ID
  Widget:NativeSetState(0)
  Widget.CheckBox_Single:NativeSetActive(bSelected)
  local Text = Option.Name
  if type(Text) == "number" then
    Text = _SP.MultiLanguageManager:GetLanguageTransData(Text)
  end
  Widget.Txt_Option:SetText(Text)
  Widget:SetVisibility(UE.ESlateVisibility.Visible)
  if self.btnSortBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.btnSortBinds[Index])
  end
  self.btnSortBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, function()
    self:OnClickedOption(Index, OptionID)
  end)
  if self.btnSortCheckboxBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.btnSortCheckboxBinds[Index])
  end
  self.btnSortCheckboxBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.CheckBox_Single.ButtonClickedEvent, self, function()
    self:OnClickedOption(Index, OptionID)
  end)
end

function c_UMG_Common_Filter_Menu_List:OnEntrySortReleased(DelegateID, Index, Widget)
  local NewIndex = Index + 1
  if self.btnSortBinds[NewIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.btnSortBinds[NewIndex])
    self.btnSortBinds[NewIndex] = nil
  end
  if self.btnSortCheckboxBinds[NewIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.btnSortCheckboxBinds[NewIndex])
    self.btnSortCheckboxBinds[NewIndex] = nil
  end
end

function c_UMG_Common_Filter_Menu_List:OnClickedOption(Index, OptionID)
  local Cb = self.Data and self.Data.OnOptionSelected
  if type(Cb) == "function" then
    Cb(OptionID, Index)
  end
  self:CloseFloatingWindow()
end

function c_UMG_Common_Filter_Menu_List:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
    self:CloseFloatingWindow()
    return true
  end
  return false
end

return c_UMG_Common_Filter_Menu_List
