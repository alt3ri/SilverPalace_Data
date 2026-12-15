local c_UMG_ProjectionPuzzle_Fight_List = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ProjectionPuzzle_Fight_List:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.BindItemListClick = {}
  self.UniFallViewItemEntryHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryInitialized, self, self.OnItemEntryInitialized)
  self.UniFallViewItemReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryReleased, self, self.OnItemEntryReleased)
  self.ProjectionPuzzleFightUI = self:GetSubModuleSystem("ProjectionPuzzle_Fight")
  self.InputSystemModule = self:GetOtherSubModule("InputSystem")
  self._HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self._OnInputDeviceChanged)
end

function c_UMG_ProjectionPuzzle_Fight_List:ClearData()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewItemEntryHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewItemReleaseHandle)
  for _, v in pairs(self.BindItemListClick) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.WidgetBP.UniFallView_Item:ClearItems()
  self.LastSelectIndex = nil
  if self._HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self._HandleInputDeviceChanged)
    self._HandleInputDeviceChanged = nil
  end
end

function c_UMG_ProjectionPuzzle_Fight_List:OnItemEntryInitialized(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  self:OnInitEntryItem(LuaIndex, Widget)
end

function c_UMG_ProjectionPuzzle_Fight_List:OnInitEntryItem(IndexN, Widget)
  if not Widget.Text_Num_NoSel or not Widget.Text_Num_Sel then
    _SP.Logger.LogError("[c_UMG_ProjectionPuzzle_Fight] OnItemEntryInitialized Widget umg error")
    return
  end
  Widget.Text_Num_NoSel:SetText(tostring(IndexN))
  Widget.Text_Num_Sel:SetText(tostring(IndexN))
  local CurrSelectItemIndex = self.ProjectionPuzzleFightUI:GetProjectionSelectItemIndex()
  if CurrSelectItemIndex == IndexN then
    self:OnClickItem(nil, IndexN)
  else
    self:OnSetItemSelect(Widget, false)
  end
  self:CheckShortKeyShow(Widget, IndexN)
  self.BindItemListClick[IndexN] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnClickItem, IndexN)
end

function c_UMG_ProjectionPuzzle_Fight_List:OnItemEntryReleased(DelegateID, Index)
  local LuaIndex = Index + 1
  local BindHandle = self.BindItemListClick[LuaIndex]
  if BindHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(BindHandle)
    self.BindItemListClick[LuaIndex] = nil
  end
end

function c_UMG_ProjectionPuzzle_Fight_List:OnClickItem(delegateID, Index)
  local ItemNum = self.WidgetBP.UniFallView_Item:GetListItems()
  if not Index or Index <= 0 or Index > ItemNum then
    return
  end
  if self.LastSelectIndex ~= nil then
    local LastWidget = self.WidgetBP.UniFallView_Item:GetEntryWidgetFromItem(self.LastSelectIndex - 1)
    if LastWidget then
      self:OnSetItemSelect(LastWidget, false)
    end
  end
  local CurrWidget = self.WidgetBP.UniFallView_Item:GetEntryWidgetFromItem(Index - 1)
  if CurrWidget then
    self:OnSetItemSelect(CurrWidget, true)
    self.ProjectionPuzzleFightUI:SelectProjectionItem(Index)
  end
  self.WidgetBP.UniFallView_Item:BP_SetSelectedItem(Index - 1)
  self.LastSelectIndex = Index
end

function c_UMG_ProjectionPuzzle_Fight_List:OnSetItemSelect(Widget, IsSelect)
  if not Widget.Panel_Sel then
    return
  end
  if IsSelect then
    Widget.Panel_Sel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Panel_Sel:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ProjectionPuzzle_Fight_List:OnUnInitialize()
  self:ClearData()
end

function c_UMG_ProjectionPuzzle_Fight_List:OnShow()
  _SP.Logger.Log("[c_UMG_ProjectionPuzzle_Fight] OnShow")
  local ProjectionItemNum = self.ProjectionPuzzleFightUI:GetProjectionItemNum()
  self.WidgetBP.UniFallView_Item:BP_SetListItems(ProjectionItemNum)
  local IsInProjectionPuzzle = self.ProjectionPuzzleFightUI:GetIsInProjectionPuzzle()
  if not IsInProjectionPuzzle then
    self.ProjectionPuzzleFightUI:EnterProjectionPuzzle(1)
  end
end

function c_UMG_ProjectionPuzzle_Fight_List:OnHidden()
end

function c_UMG_ProjectionPuzzle_Fight_List:_OnInputDeviceChanged(DeviceType)
  local ItemNum = self.WidgetBP.UniFallView_Item:GetListItems()
  for i = 1, ItemNum do
    local Widget = self.WidgetBP.UniFallView_Item:GetEntryWidgetFromItem(i - 1)
    self:CheckShortKeyShow(Widget, i)
  end
end

function c_UMG_ProjectionPuzzle_Fight_List:CheckShortKeyShow(Widget, IndexN)
  local ItemNum = self.WidgetBP.UniFallView_Item:GetListItems()
  if ItemNum < 2 or not Widget then
    return
  end
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    Widget.InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if 1 == IndexN then
      Widget.InputPrompt:WBPSetText("<img id=\"Gamepad_DPad_Up\"/>")
    elseif 2 == IndexN then
      Widget.InputPrompt:WBPSetText("<img id=\"Gamepad_DPad_Left\"/>")
    elseif 3 == IndexN then
      Widget.InputPrompt:WBPSetText("<img id=\"Gamepad_DPad_Down\"/>")
    end
  elseif 1 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    Widget.InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if 1 == IndexN then
      Widget.InputPrompt:WBPSetText("<img id=\"One\"/>")
    elseif 2 == IndexN then
      Widget.InputPrompt:WBPSetText("<img id=\"Two\"/>")
    elseif 3 == IndexN then
      Widget.InputPrompt:WBPSetText("<img id=\"Three\"/>")
    end
  end
end

function c_UMG_ProjectionPuzzle_Fight_List:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_L or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LT then
      _SP.Logger.Log("[c_UMG_ProjectionPuzzle_Fight_List] OnKeyHappened_UIManager L")
      return true
    end
    local ItemNum = self.WidgetBP.UniFallView_Item:GetListItems()
    if ItemNum >= 2 then
      if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_1 or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Up then
        _SP.Logger.Log("[c_UMG_ProjectionPuzzle_Fight_List] OnKeyHappened_UIManager 1")
        self:OnClickItem(nil, 1)
        return true
      elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_2 or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Left then
        _SP.Logger.Log("[c_UMG_ProjectionPuzzle_Fight_List] OnKeyHappened_UIManager 2")
        self:OnClickItem(nil, 2)
        return true
      elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_3 or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Down then
        _SP.Logger.Log("[c_UMG_ProjectionPuzzle_Fight_List] OnKeyHappened_UIManager 3")
        self:OnClickItem(nil, 3)
        return true
      end
    end
  end
  return false
end

return c_UMG_ProjectionPuzzle_Fight_List
