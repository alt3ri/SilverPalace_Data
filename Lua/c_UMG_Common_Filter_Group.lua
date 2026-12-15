local c_UMG_Common_Filter_Group = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)
local FILTER_MENU_SUSPENSION_CONFIG_ID = 10003

local function CountOptionList(OptionList)
  if type(OptionList) ~= "table" then
    return 0
  end
  return #OptionList
end

local function ReadBPBool(WidgetBP, FieldName, Fallback)
  if nil == WidgetBP or nil == WidgetBP[FieldName] then
    return true == Fallback
  end
  return true == WidgetBP[FieldName]
end

local function IsGamepadInput()
  return 2 == _SP.GameSettingSystem:GetCurrentInputDevice()
end

function c_UMG_Common_Filter_Group:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WBP_Common_Filter_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Size_Filter_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WBP_Common_Sort_Txt_Option_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WBP_Common_Reverse_Cell_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    WBP_Common_Reverse_Cell_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.Data = nil
  self.FloatingWindowCloseBindID = nil
  self.bFilterMenuOpen = false
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_Common_Filter_Group:OnUnInitialize()
  if self.bFilterMenuOpen then
    self:CloseFilterMenuFloatingWindow()
  end
  self:ClearFloatingWindowCloseCallback()
  if self.InputDeviceChangedHandle ~= nil then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self.Data = nil
  self.bFilterMenuOpen = false
end

function c_UMG_Common_Filter_Group:OnInputDeviceChanged(DeviceType)
  if self.bFilterMenuOpen then
    self:CloseFilterMenuFloatingWindow()
  end
end

function c_UMG_Common_Filter_Group:OnHidden()
  if self.bFilterMenuOpen then
    self:CloseFilterMenuFloatingWindow()
  end
end

function c_UMG_Common_Filter_Group:SetShowData(...)
  local data = (...)
  if type(data) ~= "table" then
    return
  end
  if self.bFilterMenuOpen then
    self:CloseFilterMenuFloatingWindow()
  end
  local Normalized = {}
  _SP.CopyTable(data, Normalized)
  self.Data = Normalized
  if self.Data.OptionList == nil then
    self.Data.OptionList = {}
  end
  self.Data.bShowSort = CountOptionList(self.Data.OptionList) > 0
  if nil == self.Data.SelectedID then
    self.Data.SelectedID = 0
  end
  if nil == self.Data.SortOrder then
    self.Data.SortOrder = 1
  end
  if nil == self.Data.bFilterActive then
    self.Data.bFilterActive = false
  end
  self:ResolveShowDefaultsFromBlueprint()
  self:NormalizeSelectedOption()
  self:ApplyChromeVisibility()
  self:SetFilterActive(self.Data.bFilterActive)
  self:ApplySortOptionText()
  self:ApplySortOrderState()
  self:ApplyKeyConsoleText()
  self:ApplyNavigationContextId()
end

function c_UMG_Common_Filter_Group:ResolveShowDefaultsFromBlueprint()
  local Data = self.Data
  local BP = self.WidgetBP
  if Data.bShowFilter == nil then
    Data.bShowFilter = ReadBPBool(BP, "bShowFilter", false)
  else
    Data.bShowFilter = Data.bShowFilter == true
  end
  if nil == Data.bShowReverse then
    Data.bShowReverse = ReadBPBool(BP, "bShowReverse", true)
  else
    Data.bShowReverse = true == Data.bShowReverse
  end
end

function c_UMG_Common_Filter_Group:NormalizeSelectedOption()
  local Data = self.Data
  if type(Data) ~= "table" then
    return
  end
  local OptionList = Data.OptionList
  if CountOptionList(OptionList) <= 0 then
    return
  end
  local Option = self:FindOptionByID(Data.SelectedID)
  if not Option then
    local First = OptionList[1]
    if First and First.ID ~= nil then
      Data.SelectedID = First.ID
    end
  end
end

function c_UMG_Common_Filter_Group:FindOptionByID(SelectedID)
  local OptionList = self.Data and self.Data.OptionList
  if type(OptionList) ~= "table" then
    return nil, nil
  end
  for Index, Option in ipairs(OptionList) do
    if Option and Option.ID == SelectedID then
      return Option, Index
    end
  end
  return nil, nil
end

function c_UMG_Common_Filter_Group:SetFilterActive(bActive)
  bActive = not not bActive
  if type(self.Data) ~= "table" then
    self.Data = {}
  end
  self.Data.bFilterActive = bActive
  if self.WidgetBP and self.WidgetBP.WBP_Common_Filter and self.WidgetBP.WBP_Common_Filter.WBPSetActive then
    self.WidgetBP.WBP_Common_Filter:WBPSetActive(bActive)
  end
end

function c_UMG_Common_Filter_Group:ApplyChromeVisibility()
  local Data = self.Data or {}
  local VisShow = UE.ESlateVisibility.SelfHitTestInvisible
  local VisHide = UE.ESlateVisibility.Collapsed
  local bShowFilter = Data.bShowFilter == true
  self.WidgetBinding.WBP_Common_Filter_Visibility = bShowFilter and VisShow or VisHide
  local bShowReverse = true == Data.bShowReverse
  local bShowSort = true == Data.bShowSort
  self.WidgetBinding.WBP_Common_Reverse_Cell_Visibility = bShowReverse and bShowSort and VisShow or VisHide
  self.WidgetBinding.Size_Filter_Visibility = bShowSort and VisShow or VisHide
end

function c_UMG_Common_Filter_Group:ApplyKeyConsoleText()
  local TextID = self.Data and self.Data.KeyConsoleTextID
  if nil == TextID then
    return
  end
  if type(TextID) == "number" then
    self:SetWidgetLuaBindingLocalizedText("Key_Console_Txt_Key_Text", TextID)
  else
    self.WidgetBinding.Key_Console_Txt_Key_Text = tostring(TextID)
  end
end

function c_UMG_Common_Filter_Group:ApplyNavigationContextId()
  if not self.WidgetBP then
    return
  end
  local Data = self.Data or {}
  local VisibleCount = 0
  if Data.bShowFilter == true then
    VisibleCount = VisibleCount + 1
  end
  if true == Data.bShowSort then
    VisibleCount = VisibleCount + 1
  end
  if true == Data.bShowReverse and true == Data.bShowSort then
    VisibleCount = VisibleCount + 1
  end
  local Id = 1 == VisibleCount and Data.bShowFilter == true and 12 or 11
  _SP.Logger.Log(string.format("[c_UMG_Common_Filter_Group:ApplyNavigationContextId] VisibleCount=%d NavigationContextId=%d", VisibleCount, Id))
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, Id, false)
end

function c_UMG_Common_Filter_Group:ApplySortOptionText()
  local Option = self:FindOptionByID(self.Data and self.Data.SelectedID)
  if not Option or Option.Name == nil then
    self.WidgetBinding.WBP_Common_Sort_Txt_Option_Text = ""
    return
  end
  local Name = Option.Name
  if type(Name) == "number" then
    self:SetWidgetLuaBindingLocalizedText("WBP_Common_Sort_Txt_Option_Text", Name)
  else
    self.WidgetBinding.WBP_Common_Sort_Txt_Option_Text = tostring(Name)
  end
end

function c_UMG_Common_Filter_Group:ApplySortOrderState()
  local SortOrder = self.Data and self.Data.SortOrder or 1
  if 1 ~= SortOrder and 2 ~= SortOrder then
    SortOrder = 1
    self.Data.SortOrder = 1
  end
  self.WidgetBinding.WBP_Common_Reverse_Cell_State = SortOrder - 1
end

function c_UMG_Common_Filter_Group:EnsureFloatingWindowCloseCallback()
  if self.FloatingWindowCloseBindID ~= nil then
    return
  end
  local GFP = self:GetOtherSubModule("GlobalFloatingPrompt")
  if not GFP then
    return
  end
  self.FloatingWindowCloseBindID = GFP:RegisterFloatingWindowCloseCallBack(self, self.OnFilterMenuFloatingWindowClosed)
end

function c_UMG_Common_Filter_Group:ClearFloatingWindowCloseCallback()
  if self.FloatingWindowCloseBindID == nil then
    return
  end
  local GFP = self:GetOtherSubModule("GlobalFloatingPrompt")
  if GFP then
    GFP:UnRegisterFloatingWindowCloseCallBack(self.FloatingWindowCloseBindID)
  end
  self.FloatingWindowCloseBindID = nil
end

function c_UMG_Common_Filter_Group:OnFilterMenuFloatingWindowClosed()
  if not self.bFilterMenuOpen then
    return
  end
  self.bFilterMenuOpen = false
  self:ClearFloatingWindowCloseCallback()
  if self.WidgetBP and self.WidgetBP.WBP_Common_Sort and self.WidgetBP.WBP_Common_Sort.WBPSetActive then
    self.WidgetBP.WBP_Common_Sort:WBPSetActive(false)
  end
  if IsGamepadInput() and self.WidgetBP and self.WidgetBP.WBP_Common_Sort then
    local Vis = self.WidgetBinding and self.WidgetBinding.Size_Filter_Visibility
    local bSortVisible = Vis ~= UE.ESlateVisibility.Collapsed and Vis ~= UE.ESlateVisibility.Hidden
    if false == bSortVisible then
      bSortVisible = self.Data and self.Data.bShowSort == true
    end
    if bSortVisible then
      _SP.UIManager:SwitchFocus(self.WidgetBP.WBP_Common_Sort)
    end
  end
  local Cb = self.Data and self.Data.OnCloseFilterMenu
  if type(Cb) == "function" then
    Cb()
  end
end

function c_UMG_Common_Filter_Group:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if not self.bFilterMenuOpen then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
    self:CloseFilterMenuFloatingWindow()
    return true
  end
  return false
end

function c_UMG_Common_Filter_Group:CloseFilterMenuFloatingWindow()
  if not self.bFilterMenuOpen then
    return
  end
  local GFP = self:GetOtherSubModule("GlobalFloatingPrompt")
  if GFP then
    GFP:CloseFloatingWindow()
  end
end

function c_UMG_Common_Filter_Group:OnOptionSelectedFromMenu(SelectedID, SelectedIndex)
  if type(self.Data) ~= "table" then
    return
  end
  self.Data.SelectedID = SelectedID
  self:ApplySortOptionText()
  local Cb = self.Data.OnFilterRuleChanged
  if type(Cb) == "function" then
    Cb({
      SelectedID = self.Data.SelectedID,
      SortOrder = self.Data.SortOrder or 1,
      SelectedIndex = SelectedIndex
    })
  end
end

function c_UMG_Common_Filter_Group:BindEvent_WBP_Common_Filter_ButtonClickedEvent()
  local Cb = self.Data and self.Data.OnClickFilter
  if type(Cb) == "function" then
    Cb()
  end
end

function c_UMG_Common_Filter_Group:BindEvent_WBP_Common_Sort_ButtonClickedEvent()
  if type(self.Data) ~= "table" then
    return
  end
  if CountOptionList(self.Data.OptionList) <= 0 then
    return
  end
  if self.bFilterMenuOpen then
    self:CloseFilterMenuFloatingWindow()
    return
  end
  local GFP = self:GetOtherSubModule("GlobalFloatingPrompt")
  if not (GFP and self.WidgetBP) or not self.WidgetBP.Slot_Top then
    _SP.Logger.LogWarn(string.format("[c_UMG_Common_Filter_Group:BindEvent_WBP_Common_Sort_ButtonClickedEvent] open menu failed: GFP or Slot_Top missing"))
    return
  end
  self:EnsureFloatingWindowCloseCallback()
  if self.WidgetBP.WBP_Common_Sort and self.WidgetBP.WBP_Common_Sort.WBPSetActive then
    self.WidgetBP.WBP_Common_Sort:WBPSetActive(true)
  end
  self.bFilterMenuOpen = true
  local MenuData = {
    OptionList = self.Data.OptionList,
    SelectedID = self.Data.SelectedID,
    OnOptionSelected = function(ID, Index)
      self:OnOptionSelectedFromMenu(ID, Index)
    end
  }
  GFP:AddFloatingWindowToTarget(self.WidgetBP.Slot_Top, FILTER_MENU_SUSPENSION_CONFIG_ID, nil, MenuData)
  local OpenCb = self.Data.OnOpenFilterMenu
  if type(OpenCb) == "function" then
    OpenCb()
  end
end

function c_UMG_Common_Filter_Group:BindEvent_WBP_Common_Reverse_Cell_ButtonClickedEvent()
  if type(self.Data) ~= "table" then
    return
  end
  local SortOrder = self.Data.SortOrder or 1
  self.Data.SortOrder = SortOrder % 2 + 1
  self:ApplySortOrderState()
  local Cb = self.Data.OnFilterRuleChanged
  if type(Cb) == "function" then
    Cb({
      SelectedID = self.Data.SelectedID,
      SortOrder = self.Data.SortOrder
    })
  end
end

function c_UMG_Common_Filter_Group:CollectVisibleHotZoneActions()
  local Result = {}
  local Data = self.Data or {}
  local BP = self.WidgetBP
  if not BP then
    return Result
  end
  if Data.bShowFilter == true and BP.WBP_Common_Filter then
    Result[#Result + 1] = {
      Kind = "Filter",
      Widget = BP.WBP_Common_Filter
    }
  end
  if true == Data.bShowSort and BP.WBP_Common_Sort then
    Result[#Result + 1] = {
      Kind = "Sort",
      Widget = BP.WBP_Common_Sort
    }
  end
  if true == Data.bShowReverse and true == Data.bShowSort and BP.WBP_Common_Reverse_Cell then
    Result[#Result + 1] = {
      Kind = "Reverse",
      Widget = BP.WBP_Common_Reverse_Cell
    }
  end
  return Result
end

function c_UMG_Common_Filter_Group:ActivateHotZoneAction(Kind)
  if "Filter" == Kind then
    self:BindEvent_WBP_Common_Filter_ButtonClickedEvent()
  elseif "Sort" == Kind then
    self:BindEvent_WBP_Common_Sort_ButtonClickedEvent()
  elseif "Reverse" == Kind then
    self:BindEvent_WBP_Common_Reverse_Cell_ButtonClickedEvent()
  end
end

return c_UMG_Common_Filter_Group
