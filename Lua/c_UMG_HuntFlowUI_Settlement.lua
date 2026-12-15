local c_UMG_HuntFlowUI_Settlement = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HuntFlowUI_Settlement:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Back_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Check_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Tracking_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Title_SPTxt_TitleItem_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    BossAvatar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_BossAvatar_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_BossAvatar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_NodeConclusion_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NodeConclusion_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_NodeConclusion_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_BattleResults_Title_Victory_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_BattleResults_Title_Victory_VX_Text_Title_Gow_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BossAvatar_Text_KilledName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BossAvatar_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BossAvatar_Overlay_NormalName_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NodeConclusion_Overlay_Normal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NodeConclusion_Overlay_Empty_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BossAvatar_WidgetSwitcher_StateBg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    BossAvatar_Img_Empty_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BossAvatar_CanvasPanel_Avatar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BossAvatar_Overlay_BuffIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.ShowItemBPDelegateList = {}
  self.HuntSettlementUISys = self:GetSubModuleSystem("HuntSettlementUI")
  self.BindItemListClick = {}
  self.UniFallViewItemEntryHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_List.BP_OnEntryInitialized, self, self.OnItemEntryInitialized)
  self.UniFallViewItemReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_List.BP_OnEntryReleased, self, self.OnItemEntryReleased)
end

function c_UMG_HuntFlowUI_Settlement:OnUnInitialize()
  self:ClearData()
  _SP.Logger.Log("[c_UMG_HuntFlowUI_Settlement] OnUnInitialize")
end

function c_UMG_HuntFlowUI_Settlement:OnShow()
  if not self._HandleInputDeviceChanged then
    self._HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self._OnInputDeviceChanged)
  end
  self:InitHuntFlowSettlement()
end

function c_UMG_HuntFlowUI_Settlement:OnHidden()
end

function c_UMG_HuntFlowUI_Settlement:ClearData()
  if self._BossAvatarIconLoadHandle then
    _SP.LoadManager:ReleaseLoadHandle(self._BossAvatarIconLoadHandle)
    self._BossAvatarIconLoadHandle = nil
  end
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewItemEntryHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewItemReleaseHandle)
  self.RewardInfoList = nil
  if self._HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self._HandleInputDeviceChanged)
    self._HandleInputDeviceChanged = nil
  end
  for _, v in pairs(self.BindItemListClick) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
end

function c_UMG_HuntFlowUI_Settlement:InitHuntFlowSettlement()
  local HuntSettlementInfo = self.HuntSettlementUISys:GetHuntSettlementInfo()
  if not HuntSettlementInfo then
    return
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_BattleResults_Title_Victory_Text_Title_Text", 1880000109)
  self:SetWidgetLuaBindingLocalizedText("UMG_BattleResults_Title_Victory_VX_Text_Title_Gow_Text", 1880000109)
  self.WidgetBP.Btn_Back.Text_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1880000179))
  self.WidgetBP.Btn_Check.Text_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1831100049))
  self.WidgetBP.Btn_Tracking.Text_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1880000108))
  if not self.HuntSettlementUISys:GetIsRewardSettlement() then
    self:InitNormalInfo(HuntSettlementInfo)
  else
    self:InitRewardInfo(HuntSettlementInfo)
  end
  self:RefreshDeviceShow()
end

function c_UMG_HuntFlowUI_Settlement:InitRewardInfo(HuntSettlementInfo)
  if not HuntSettlementInfo.RewardInfoList or 0 == #HuntSettlementInfo.RewardInfoList then
    _SP.Logger.LogError("c_UMG_HuntFlowUI_Settlement:InitRewardInfo")
    self.HuntSettlementUISys:TryExitSystem()
    return
  end
  self:SetWidgetLuaBindingValue("Btn_Back_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Btn_Check_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Btn_Tracking_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", 0)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Title_SPTxt_TitleItem_Text", 1831100027)
  local RewardCount = #HuntSettlementInfo.RewardInfoList
  if not RewardCount and 0 == RewardCount then
    self.HuntSettlementUISys:TryExitSystem()
    return
  end
  self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
  self.WidgetBP.UniFallView_List:BP_SetListItems(RewardCount)
end

function c_UMG_HuntFlowUI_Settlement:OnCommonInPlayEnd()
  local HuntSettlementInfo = self.HuntSettlementUISys:GetHuntSettlementInfo()
  if not HuntSettlementInfo then
    return
  end
  if 5 ~= HuntSettlementInfo.HuntSettlementType then
    return
  end
  local RewardCount = #HuntSettlementInfo.RewardInfoList
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
  self.WidgetBP.UniFallView_List:BP_SetListItems(RewardCount)
end

function c_UMG_HuntFlowUI_Settlement:_OnInputDeviceChanged(DeviceType)
  self:RefreshDeviceShow()
end

function c_UMG_HuntFlowUI_Settlement:RefreshDeviceShow()
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    local HuntSettlementInfo = self.HuntSettlementUISys:GetHuntSettlementInfo()
    if 5 ~= HuntSettlementInfo.HuntSettlementType then
      self.WidgetBP.Btn_Tracking.Key_Console:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001001))
    else
      self.WidgetBP.Btn_Check.Key_Console:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001001))
      self.WidgetBP.Btn_Back.Key_Console:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001002))
    end
  end
end

function c_UMG_HuntFlowUI_Settlement:InitNormalInfo(HuntSettlementInfo)
  if 5 ~= HuntSettlementInfo.HuntSettlementType then
    self:SetWidgetLuaBindingValue("Btn_Back_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_Check_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_Tracking_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  _SP.Logger.Log(string.format("c_UMG_HuntFlowUI_Settlement InitNormalInfo: HuntSettlementType:%d", HuntSettlementInfo.HuntSettlementType))
  if 1 == HuntSettlementInfo.HuntSettlementType then
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", 2)
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Title_SPTxt_TitleItem_Text", 1831100044)
    if HuntSettlementInfo.RemainingNodeCount > 0 then
      self:SetWidgetLuaBindingValue("Text_NodeConclusion_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      local CountContent = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1831100045), HuntSettlementInfo.RemainingNodeCount)
      self.WidgetBinding.Text_NodeConclusion_Text = CountContent
    else
      self:SetWidgetLuaBindingValue("Text_NodeConclusion_Visibility", UE.ESlateVisibility.Collapsed)
    end
    self:SetWidgetLuaBindingValue("NodeConclusion_Overlay_Empty_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("NodeConclusion_Overlay_Normal_Visibility", UE.ESlateVisibility.Collapsed)
  elseif 2 == HuntSettlementInfo.HuntSettlementType then
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", 2)
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Title_SPTxt_TitleItem_Text", 1831100046)
    self:SetWidgetLuaBindingValue("Text_NodeConclusion_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("NodeConclusion_Overlay_Empty_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("NodeConclusion_Overlay_Normal_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  elseif 3 == HuntSettlementInfo.HuntSettlementType then
    self:InitBossNodeNormal()
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", 1)
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Title_SPTxt_TitleItem_Text", 1831100047)
    self:InitBossInfo(HuntSettlementInfo.BossNodeID, HuntSettlementInfo.HuntID)
    if HuntSettlementInfo.RemainingNodeCount > 0 then
      self:SetWidgetLuaBindingValue("Text_BossAvatar_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      local CountContent = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1831100048), HuntSettlementInfo.RemainingNodeCount)
      self.WidgetBinding.Text_BossAvatar_Text = CountContent
    else
      self:SetWidgetLuaBindingValue("Text_BossAvatar_Visibility", UE.ESlateVisibility.Collapsed)
    end
    self:ShowBossNodeUnLock()
  elseif 4 == HuntSettlementInfo.HuntSettlementType then
    self:InitBossNodeNormal()
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", 1)
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Title_SPTxt_TitleItem_Text", 1831100043)
    self:InitBossInfo(HuntSettlementInfo.BossNodeID, HuntSettlementInfo.HuntID)
    if HuntSettlementInfo.RemainingNodeCount > 0 then
      self:SetWidgetLuaBindingValue("Text_BossAvatar_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      local CountContent = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1831100048), HuntSettlementInfo.RemainingNodeCount)
      self.WidgetBinding.Text_BossAvatar_Text = CountContent
    else
      self:SetWidgetLuaBindingValue("Text_BossAvatar_Visibility", UE.ESlateVisibility.Collapsed)
    end
    self:InitBossIcon(HuntSettlementInfo)
  end
end

function c_UMG_HuntFlowUI_Settlement:InitBossInfo(BossNodeID, HuntID)
  local HuntUITable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntUITable, HuntID)
  if not HuntUITable then
    return
  end
  local HuntNodeUITable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntNodeUITable, BossNodeID)
  if not HuntNodeUITable then
    return
  end
  local NameText = self:GetLocalizedText(HuntNodeUITable and HuntNodeUITable.CardNameID or HuntNodeUITable.NameID or 0)
  self.WidgetBP.BossAvatar.Text_KilledName:SetText(NameText)
  self.WidgetBP.BossAvatar.Text_Name:SetText(NameText)
  self:SetWidgetLuaBindingValue("BossAvatar_WidgetSwitcher_StateBg_ActiveWidgetIndex", 0)
  self:SetWidgetLuaBindingValue("BossAvatar_CanvasPanel_Avatar_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("BossAvatar_Img_Empty_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("BossAvatar_Overlay_NormalName_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("BossAvatar_Overlay_BuffIcon_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_HuntFlowUI_Settlement:GetLocalizedText(TextID)
  if nil == TextID or 0 == TextID or "" == TextID then
    return ""
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(TextID) or ""
end

function c_UMG_HuntFlowUI_Settlement:ShowBossNodeUnLock()
  self:SetWidgetLuaBindingValue("BossAvatar_WidgetSwitcher_StateBg_ActiveWidgetIndex", 1)
  self:SetWidgetLuaBindingValue("BossAvatar_CanvasPanel_Avatar_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("BossAvatar_Img_Empty_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("BossAvatar_Overlay_NormalName_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("BossAvatar_Overlay_BuffIcon_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_HuntFlowUI_Settlement:InitBossNodeNormal()
  local AvatarWidget = self.WidgetBP.BossAvatar
  if not AvatarWidget then
    return
  end
  AvatarWidget.Overlay_Killed:SetVisibility(UE.ESlateVisibility.Collapsed)
  AvatarWidget.CP_Killed:SetVisibility(UE.ESlateVisibility.Collapsed)
  local AvatarColor = AvatarWidget.AvatarColor
  if AvatarColor and AvatarColor[1] then
    AvatarWidget.Icon_Avatar:SetColorAndOpacity(AvatarColor[1])
  end
end

function c_UMG_HuntFlowUI_Settlement:BindEvent_Btn_Tracking_ButtonClickedEvent()
  _SP.Logger.Log("c_UMG_HuntFlowUI_Settlement:BindEvent_Btn_Tracking_ButtonClickedEvent")
  self.HuntSettlementUISys:TryExitSystem()
  self.HuntModule = self:GetOtherSubModule("MonsterHunt")
  if self.HuntModule then
    local HuntSource = self.HuntModule.OpenDetectiveHandbookSource
    self.HuntModule:OpenDetectiveHandbook(HuntSource.MapStateBtn)
  end
end

function c_UMG_HuntFlowUI_Settlement:InitBossIcon(HuntSettlementInfo)
  local HuntUITable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntUITable, HuntSettlementInfo.HuntID)
  if not HuntUITable then
    return
  end
  self._BossAvatarIconLoadHandle = _SP.LoadManager:AsyncLoadAsset(HuntUITable.HuntIconPath, self, self.OnBossAvatarIconsLoadFinished)
end

function c_UMG_HuntFlowUI_Settlement:OnBossAvatarIconsLoadFinished(Handle, Texture)
  self:SetBossAvatarTexture(self.WidgetBP.BossAvatar.Icon_Avatar, "BaseColorTexture", Texture)
  self:SetBossAvatarTexture(self.WidgetBP.BossAvatar.Icon_AvatarBg, "BaseColorTexture", Texture)
  self:SetBossAvatarTexture(self.WidgetBP.BossAvatar.Icon_FocusBg, "MaskTexture", Texture)
end

function c_UMG_HuntFlowUI_Settlement:SetBossAvatarTexture(WidgetBP, Parameter, Texture)
  if WidgetBP then
    local ImageMaterial = WidgetBP:GetDynamicMaterial()
    if ImageMaterial and Texture then
      ImageMaterial:SetTextureParameterValue(Parameter, Texture)
    end
  end
end

function c_UMG_HuntFlowUI_Settlement:OnItemEntryInitialized(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  if not Widget then
    return
  end
  local HuntSettlementInfo = self.HuntSettlementUISys:GetHuntSettlementInfo()
  if not HuntSettlementInfo then
    return
  end
  local RewardList = HuntSettlementInfo.RewardInfoList
  if LuaIndex > #RewardList then
    return
  end
  local ItemController = self.ViewModel:GetWidgetLuaObjectByUserWidget(Widget)
  if ItemController then
    local Reward = RewardList[LuaIndex]
    if Reward then
      ItemController:SetItemID(Reward.ItemID, Reward.ItemNum)
    end
  else
    local Reward = RewardList[LuaIndex]
    if Reward then
      self.ShowItemBPDelegateList[LuaIndex] = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, Reward.ItemID, Reward.ItemNum, nil, true)
    end
  end
  self.BindItemListClick[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickItem, LuaIndex)
end

function c_UMG_HuntFlowUI_Settlement:OnClickItem(delegateID, Index)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_HuntFlowUI_Settlement : Popup is nil")
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  if not PopupSystem then
    return
  end
  local HuntSettlementInfo = self.HuntSettlementUISys:GetHuntSettlementInfo()
  if not HuntSettlementInfo then
    return
  end
  local RewardList = HuntSettlementInfo.RewardInfoList
  if not RewardList then
    return
  end
  local ItemIDList = {}
  for _, Reward in pairs(RewardList) do
    ItemIDList[#ItemIDList + 1] = Reward.ItemID
  end
  local args = {ItemListIds = ItemIDList, CurClickIndex = Index}
  PopupSystem:OnShowPropsTips(args)
end

function c_UMG_HuntFlowUI_Settlement:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  _SP.Logger.Log("[c_UMG_HuntFlowUI_Settlement] OnKeyHappened_UIManager")
  if false == bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LS then
    self:OnClickItem(nil, 1)
    return true
  end
  return false
end

function c_UMG_HuntFlowUI_Settlement:OnItemEntryReleased(DelegateID, Index)
  local LuaIndex = Index + 1
  local BindHandle = self.BindItemListClick[LuaIndex]
  if BindHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(BindHandle)
    self.BindItemListClick[LuaIndex] = nil
  end
  if self.ShowItemBPDelegateList[LuaIndex] then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.ShowItemBPDelegateList[LuaIndex])
    self.ShowItemBPDelegateList[LuaIndex] = nil
  end
end

function c_UMG_HuntFlowUI_Settlement:BindEvent_Btn_Back_ButtonClickedEvent()
  self.HuntSettlementUISys:TryExitSystem()
end

function c_UMG_HuntFlowUI_Settlement:BindEvent_Btn_Check_ButtonClickedEvent()
  self.HuntSettlementUISys:TryExitSystem()
  local HuntSettlementInfo = self.HuntSettlementUISys:GetHuntSettlementInfo()
  if HuntSettlementInfo and 5 == HuntSettlementInfo.HuntSettlementType then
    local HuntModule = self:GetOtherSubModule("MonsterHunt")
    if HuntModule then
      local HuntSource = HuntModule.OpenDetectiveHandbookSource
      HuntModule:OpenDetectiveHandbook(HuntSource.KilledBoss)
    end
  end
end

return c_UMG_HuntFlowUI_Settlement
