local c_UMG_Common_Btn_LimitedText = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Common_Btn_LimitedText:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
end

function c_UMG_Common_Btn_LimitedText:OnUnInitialize()
end

function c_UMG_Common_Btn_LimitedText:OnShow()
end

function c_UMG_Common_Btn_LimitedText:OnHidden()
end

function c_UMG_Common_Btn_LimitedText:SetLimitedParams(WidgetSwitcherIndex, LimitTextID, UnLockParams)
  self.isBuild = false
  if WidgetSwitcherIndex then
    self:SetWidgetLuaBindingValue("WidgetSwitcher_ActiveWidgetIndex", WidgetSwitcherIndex)
  end
  if LimitTextID then
    self:SetWidgetLuaBindingLocalizedText("Text_Limited_Text", LimitTextID)
  end
  if not UnLockParams then
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local AccessPathModule = self:GetOtherSubModule("AccessPath")
  if not AccessPathModule then
    _SP.Logger.LogError("c_UMG_Common_Btn_LimitedText:SetLimitedParams: AccessPathModule is nil")
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self.UnLockParams = UnLockParams
  local UnLockItemID = UnLockParams.UnLockItemID
  local AccessPathParamList
  if UnLockItemID then
    local item_ui_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, UnLockItemID)
    if nil ~= item_ui_cfg then
      local AccessPathIDList = item_ui_cfg.AccessPathIDs
      if AccessPathIDList then
        AccessPathParamList = AccessPathIDList
      end
    end
  elseif UnLockParams.AccessPathParamList then
    AccessPathParamList = UnLockParams.AccessPathParamList
  end
  local AccessPathDataList = AccessPathParamList and AccessPathModule:BuildAccessPathDataList(AccessPathParamList) or {}
  if not AccessPathDataList or 0 == #AccessPathDataList then
    self:SetWidgetLuaBindingLocalizedText("Text_Limited_Text", 1010219999)
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self.AccessPathParamList = AccessPathParamList
  self:UpdateBtnContext(AccessPathDataList)
  local LimitText = AccessPathDataList[1] and AccessPathDataList[1].OuterTitle or AccessPathDataList[1].Title
  if LimitText then
    self:SetWidgetLuaBindingValue("Text_Limited_Text", LimitText)
  else
    _SP.Logger.LogWarn("c_UMG_Common_Btn_LimitedText:SetLimitedParams: LimitText is nil")
  end
end

function c_UMG_Common_Btn_LimitedText:UpdateBtnContext(AccessPathDataList)
  self.AccessPathDataList = AccessPathDataList
  local AccessPathNum = #AccessPathDataList
  if AccessPathNum > 1 then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", 0)
  else
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false)
    local AccessPathData = AccessPathDataList[1]
    if AccessPathData:HasJump() and AccessPathData:CanJump() then
      self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", 1)
      self:SetWidgetLuaBindingValue("WidgetSwitcher_State_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetWidgetLuaBindingValue("WidgetSwitcher_State_Visibility", UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_Common_Btn_LimitedText:BindEvent_Btn_MultipleCheck_ButtonClickedEvent()
  local Param = {
    AccessPathParamList = self.AccessPathParamList
  }
  _SP.SystemFunctionController:SwitchDependentGroup("AccessPathUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "AccessPathUI", Param, false)
end

function c_UMG_Common_Btn_LimitedText:BindEvent_Btn_SingleCheck_ButtonClickedEvent()
  local IsNeedComfirmJump = self.UnLockParams.IsNeedComfirmJump
  local ComfirmContent = self.UnLockParams.ComfirmContent
  if IsNeedComfirmJump and ComfirmContent then
    local PopSubModule = self:GetOtherSubModule("Popup")
    if not PopSubModule then
      _SP.Logger.LogFormat("c_UMG_Common_Btn_LimitedText:BindEvent_Btn_SingleCheck_ButtonClickedEvent PopSubModule is nil")
      return
    end
    local args = {}
    args.content = ComfirmContent
    args.confirmCallBack = self.OnConfirmFuction
    args.cancelCallBack = self.OnCancelFuction
    args.luaObject = self
    PopSubModule:OnOpenDialog(args)
  else
    self:OnConfirmFuction()
  end
end

function c_UMG_Common_Btn_LimitedText:OnConfirmFuction()
  local AccessPathData = self.AccessPathDataList[1]
  AccessPathData:ExecuteJump()
end

function c_UMG_Common_Btn_LimitedText:OnCancelFuction()
end

return c_UMG_Common_Btn_LimitedText
