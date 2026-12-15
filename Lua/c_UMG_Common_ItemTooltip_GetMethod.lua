local c_UMG_Common_ItemTooltip_GetMethod = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Common_ItemTooltip_GetMethod:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_GetMethod_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VerticalBox_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetWidgetLuaBindingLocalizedText("Text_GetMethod_Text", 1010700071)
  self.BindInitJump = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_MethodList.BP_OnEntryInitialized, self, self.JumpEntryInitialized)
  self.BindReleasedJump = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_MethodList.BP_OnEntryReleased, self, self.JumpEntryReleased)
  self.AccessPathModule = self:GetOtherSubModule("AccessPath")
  if not self.AccessPathModule then
    _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_GetMethod:OnInitialize() AccessPath module is nil")
  end
  self.Delegate_ButtonHover_Btn_Jump = _SP.DeclarationUtil.LuaDelegate()
  self.BindClickJump = {}
end

function c_UMG_Common_ItemTooltip_GetMethod:OnUnInitialize()
  if self.BindInitJump then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindInitJump)
    self.BindInitJump = nil
  end
  if self.BindReleasedJump then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindReleasedJump)
    self.BindReleasedJump = nil
  end
  self:OnHidden()
  self.BindClickJump = nil
  self.AccessPathModule = nil
  self:UnBindHoverEvent_JumpBtn()
end

function c_UMG_Common_ItemTooltip_GetMethod:OnShow()
end

function c_UMG_Common_ItemTooltip_GetMethod:OnHidden()
  self:UnRegisterJumpBtnBind()
  self.BindClickJump = {}
  self.SourceDatas = nil
  self.IsShowJumpLocked = nil
  self.SourceController = nil
  self.CloseFunctionName = nil
  self.GetMethodItemID = nil
end

function c_UMG_Common_ItemTooltip_GetMethod:UnRegisterJumpBtnBind()
  for _, DelegateInfo in pairs(self.BindClickJump) do
    if DelegateInfo then
      _SP.DelegateEntry:UnRegisterCppDelegate(DelegateInfo.OnClicked)
      _SP.DelegateEntry:UnRegisterCppDelegate(DelegateInfo.OnHovered)
    end
  end
end

function c_UMG_Common_ItemTooltip_GetMethod:SetGetMethodByItemID(ItemID, IsShowJumpLocked)
  if nil == ItemID then
    _SP.Logger.LogError("c_UMG_Common_ItemTooltip_GetMethod:SetGetMethodByItemID(): ItemID is nil")
    return
  end
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  local ItemData = ItemTableReader and ItemTableReader:GetItemInfoById(ItemID)
  if not ItemData then
    _SP.Logger.LogError("c_UMG_Common_ItemTooltip_GetMethod:SetGetMethodByItemID() ItemData is nil  ItemID = " .. ItemID)
    return
  end
  self.IsShowJumpLocked = IsShowJumpLocked
  self.GetMethodItemID = ItemID
  self.SourceDatas = self.AccessPathModule and self.AccessPathModule:BuildAccessPathDataList(ItemData.AccessPathIDs) or {}
  self:UnRegisterJumpBtnBind()
  self.BindClickJump = {}
  local JumpNum = #self.SourceDatas
  if JumpNum <= 0 then
    self:SetWidgetLuaBindingValue("VerticalBox_Content_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetWidgetLuaBindingValue("VerticalBox_Content_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.UniFallView_MethodList:BP_SetListItems(JumpNum)
end

function c_UMG_Common_ItemTooltip_GetMethod:SetCloseSourceParam(SourceController, CloseFunctionName)
  self.SourceController = SourceController
  self.CloseFunctionName = CloseFunctionName
end

function c_UMG_Common_ItemTooltip_GetMethod:IsExistMethod()
  if self.SourceDatas and #self.SourceDatas > 0 then
    return true
  end
  return false
end

function c_UMG_Common_ItemTooltip_GetMethod:BindHoverEvent_JumpBtn(LuaObject, CallBackFunc, ...)
  if not self.Delegate_ButtonHover_Btn_Jump then
    return
  end
  self.Delegate_ButtonHover_Btn_Jump:Bind(LuaObject, CallBackFunc, ...)
end

function c_UMG_Common_ItemTooltip_GetMethod:UnBindHoverEvent_JumpBtn()
  if not self.Delegate_ButtonHover_Btn_Jump then
    return
  end
  self.Delegate_ButtonHover_Btn_Jump:UnBind()
end

function c_UMG_Common_ItemTooltip_GetMethod:JumpEntryInitialized(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local SourceData = self.SourceDatas[LuaIndex]
  if not SourceData then
    return
  end
  local IsUnLock = SourceData.JumpID <= 0 and SourceData.JumpCallback == nil or SourceData:CanJump()
  local Desc = SourceData.Title
  if SourceData.JumpID <= 0 and SourceData.JumpCallback == nil then
    Widget.Btn_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if Widget.Image_Arrow then
      Widget.Image_Arrow:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  else
    if self.IsShowJumpLocked then
      IsUnLock = false
    end
    Widget.Btn_Select:SetVisibility(UE.ESlateVisibility.Visible)
    if Widget.Image_Arrow then
      Widget.Image_Arrow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if self.BindClickJump[LuaIndex] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.BindClickJump[LuaIndex].OnClicked)
      _SP.DelegateEntry:UnRegisterCppDelegate(self.BindClickJump[LuaIndex].OnHovered)
    end
    self.BindClickJump[LuaIndex] = {}
    self.BindClickJump[LuaIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Select.OnClicked, self, self.OnClickedJump, SourceData)
    self.BindClickJump[LuaIndex].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Select.OnHovered, self, self.OnEntryHover, LuaIndex)
  end
  if Desc then
    Widget.Text_GetMethod_1:SetText(Desc)
    Widget.Text_GetMethod_2:SetText(Desc)
  end
  Widget.Normal:SetVisibility(IsUnLock and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  Widget.Locked:SetVisibility(IsUnLock and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Common_ItemTooltip_GetMethod:JumpEntryReleased(DelegateID, Index, Widget)
end

function c_UMG_Common_ItemTooltip_GetMethod:OnClickedJump(DelegateID, SourceData)
  if not SourceData then
    return
  end
  local IsUnLocked = SourceData:CanJump()
  local IsJumpValid = SourceData:IsJumpValid()
  local LockReason = 1010700122
  if not (not self.IsShowJumpLocked and IsJumpValid) or not IsUnLocked and self:IsInSpecialState() then
    LockReason = 1010700147
  end
  if self.IsShowJumpLocked then
    IsUnLocked = false
  end
  if not IsUnLocked then
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule and LockReason > 0 then
      PopupModule:ShowToastWidgetByID(LockReason)
    end
    return
  end
  local CloseFunc = self.SourceController and self.SourceController[self.CloseFunctionName]
  if CloseFunc then
    CloseFunc(self.SourceController)
  end
  local jump_extra_params
  if self.GetMethodItemID ~= nil then
    jump_extra_params = {
      ItemID = self.GetMethodItemID
    }
  end
  SourceData:ExecuteJump(jump_extra_params)
end

function c_UMG_Common_ItemTooltip_GetMethod:IsInSpecialState()
  local RomanticDateModule = self:GetOtherSubModule("RomanticDate")
  if RomanticDateModule then
    return RomanticDateModule:IsInRomanticDateState()
  end
  return false
end

function c_UMG_Common_ItemTooltip_GetMethod:OnEntryHover(DelegateID, LuaIndex)
  local CurInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 2 ~= CurInputDeviceType then
    return
  end
  if self.Delegate_ButtonHover_Btn_Jump then
    self.Delegate_ButtonHover_Btn_Jump:ExecuteIfBind(LuaIndex)
  end
end

function c_UMG_Common_ItemTooltip_GetMethod:TryJudgeCanJump(SourceID, JumpTypeID)
  if not SourceID then
    return false, 0
  end
  if self.IsShowJumpLocked then
    return false, 1010700147
  end
  local isUnLocked = _SP.SystemFunctionController:IsSystemJumpUnlock(SourceID)
  local canExecute = _SP.SystemFunctionController:CanExecuteSystemJump(SourceID)
  if not isUnLocked or not canExecute then
    return false, 1010700122
  end
  return true, 0
end

return c_UMG_Common_ItemTooltip_GetMethod
