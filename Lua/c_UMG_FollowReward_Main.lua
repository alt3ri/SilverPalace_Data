local c_UMG_FollowReward_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local MaxRewardNum = 5
local BaseRewardName = "SocialMedia_Reward_"

function c_UMG_FollowReward_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Media_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_MediaReward_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SocialMedia_Reward_1_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SocialMedia_Reward_1_Txt_Num_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SocialMedia_Reward_2_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SocialMedia_Reward_2_Txt_Num_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SocialMedia_Reward_3_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SocialMedia_Reward_3_Txt_Num_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SocialMedia_Reward_4_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SocialMedia_Reward_4_Txt_Num_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SocialMedia_Reward_5_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SocialMedia_Reward_5_Txt_Num_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Reward_Txt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Reward_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:SetWidgetLuaBindingLocalizedText("Txt_Title_Text", 1012310001)
  self:SetWidgetLuaBindingLocalizedText("Txt_Media_Text", 1012310003)
  self:SetWidgetLuaBindingLocalizedText("Txt_MediaReward_Text", 1012310004)
  self:SetWidgetLuaBindingLocalizedText("Txt_Reward_Text", 1012310005)
  for i = 1, MaxRewardNum do
    self.WidgetBinding["SocialMedia_Reward_" .. i .. "_Txt_Num_Text"] = tostring(i)
  end
  self.ProgressData = self.WidgetBP.ProgressData:ToTable()
  self.RewardBtnOnClicked = {}
  self.RewardRedDotRegisterIDs = {}
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.BarMaterialList = {}
  for i = 1, 3 do
    self.BarMaterialList[i] = self.WidgetBP["Line_0" .. tonumber(i) .. "_Y"]:GetDynamicMaterial()
  end
end

function c_UMG_FollowReward_Main:OnUnInitialize()
  self:UnRegisterRewardRedDots()
end

function c_UMG_FollowReward_Main:OnShow()
  self:MarkEntryRedDotRead()
  if not self:TryGetFollowRewardSys() then
    return
  end
  self:RegisterRewardRedDots()
  self:UpdateRewardList()
  self:RegisterFollowRewardStateChanged()
  self.ItemList = {}
  self.FollowChannelList = self.FollowRewardSys:GetFollowChannelList() or {}
  self.WidgetBP.List_SocialMedia:BP_ResetItems(#self.FollowChannelList)
end

function c_UMG_FollowReward_Main:OnHidden()
  self:UnRegisterFollowRewardStateChanged()
  self:UnRegisterRewardRedDots()
  if self.ViewModel then
    self.ViewModel:CloseWidget("UMG_FollowReward_QRCode")
  end
end

function c_UMG_FollowReward_Main:RegisterFollowRewardStateChanged()
  if not self:TryGetFollowRewardSys() then
    return
  end
  self.StateChangedHandle = self.FollowRewardSys:RegisterOnFollowRewardStateChanged(self, self.OnFollowRewardStateChanged)
end

function c_UMG_FollowReward_Main:UnRegisterFollowRewardStateChanged()
  if not self:TryGetFollowRewardSys() or not self.StateChangedHandle then
    return
  end
  self.FollowRewardSys:UnRegisterOnFollowRewardStateChanged(self.StateChangedHandle)
end

function c_UMG_FollowReward_Main:OnFollowRewardStateChanged()
  self.FollowChannelList = self.FollowRewardSys:GetFollowChannelList() or {}
  self:UpdateRewardList()
  for Index, Value in ipairs(self.FollowChannelList) do
    self:UpdataFollowRewardItem(Index)
  end
end

function c_UMG_FollowReward_Main:UpdateRewardList()
  if not self:TryGetFollowRewardSys() then
    return
  end
  local Cur, Total = self.FollowRewardSys:GetProgress()
  self.IsReceivedAll = Cur == Total
  local Value = self.ProgressData[math.min((Cur or 0) + 1, MaxRewardNum + 1)]
  self.BarMaterialList[1]:SetScalarParameterValue("DissolveProgress", Value.X)
  self.BarMaterialList[2]:SetScalarParameterValue("DissolveProgress", Value.Y)
  self.BarMaterialList[3]:SetScalarParameterValue("DissolveProgress", Value.Z)
  self.IsAllToObtain = true
  local RewardTierList = self.FollowRewardSys:GetRewardTierList()
  self.RewardList = {}
  for i = 1, MaxRewardNum do
    local value = RewardTierList[i]
    if value then
      local DropReward = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(value.DropID)
      self.RewardList[i] = self.ParseIdNum(DropReward)
      local IsClaimed = self.FollowRewardSys:IsRewardClaimed(i)
      local IsClaimable = self.FollowRewardSys:IsRewardClaimable(i)
      self:SetRewardState(i, self.RewardList[i], IsClaimed, IsClaimable)
      if self.IsAllToObtain then
        self.IsAllToObtain = IsClaimed and not IsClaimable
      end
    end
  end
  if self.IsReceivedAll and self.IsAllToObtain then
    for i = 1, MaxRewardNum do
      self:SetWidgetLuaBindingValue("SocialMedia_Reward_" .. i .. "_Txt_Num_Visibility", UE.ESlateVisibility.Hidden)
    end
    self:SetWidgetLuaBindingValue("Panel_Reward_Txt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Panel_Reward_Txt_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_FollowReward_Main:SetRewardState(Index, ItemData, IsClaimed, IsClaimable)
  local ItemWidget = self.WidgetBP[BaseRewardName .. tonumber(Index)]
  if not ItemWidget then
    return
  end
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, ItemWidget.Item_Reward, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, ItemData.id, ItemData.count, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, false, nil)
  _SP.UIManager.UIItemBPManager:SetItemSpecialState(ItemWidget.Item_Reward, not (not IsClaimed or IsClaimable) and _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received or _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None)
  ItemWidget.Img_BG_Normal:SetVisibility((IsClaimed or IsClaimable) and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  ItemWidget.Img_BG_Finish:SetVisibility((IsClaimed or IsClaimable) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  ItemWidget.Panel_Finish:SetVisibility(IsClaimable and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.RewardBtnOnClicked[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemWidget.Item_Reward.Btn_ClickArea.OnClicked, self, self.OnClickedRewardBtn, Index)
end

function c_UMG_FollowReward_Main:MarkEntryRedDotRead()
  if not self.RedDotUIModule then
    self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  end
  if not self.RedDotUIModule then
    return
  end
  self.RedDotUIModule:MarkStaticRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.MainMenu_FollowReward)
end

function c_UMG_FollowReward_Main:RegisterRewardRedDots()
  self:UnRegisterRewardRedDots()
  if not self.RedDotUIModule then
    self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  end
  if not self.RedDotUIModule or not self:TryGetFollowRewardSys() then
    return
  end
  local RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.FollowReward_Reward
  local RewardTierList = self.FollowRewardSys:GetRewardTierList()
  for Index = 1, MaxRewardNum do
    local Tier = RewardTierList[Index]
    local ItemWidget = self.WidgetBP[BaseRewardName .. Index]
    local RedDotWidget = Tier and ItemWidget and ItemWidget.Item_Reward and ItemWidget.Item_Reward.RedDot
    if RedDotWidget then
      self.RewardRedDotRegisterIDs[Tier.ID] = self.RedDotUIModule:RegisterRedDotWidget(RedDotType, RedDotWidget, Tier.ID)
    end
  end
end

function c_UMG_FollowReward_Main:UnRegisterRewardRedDots()
  if not self.RedDotUIModule or not self.RewardRedDotRegisterIDs then
    return
  end
  for TierID, RegisterID in pairs(self.RewardRedDotRegisterIDs) do
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
    self.RewardRedDotRegisterIDs[TierID] = nil
  end
end

function c_UMG_FollowReward_Main:OnClickedRewardBtn(_, Index)
  if not self.RewardList[Index] then
    return
  end
  local IsClaimed = self.FollowRewardSys:IsRewardClaimable(Index)
  if IsClaimed then
    local TierIDList = {}
    for i = 1, MaxRewardNum do
      if self.RewardList[i] and self.FollowRewardSys:IsRewardClaimable(i) then
        table.insert(TierIDList, i)
      end
    end
    if #TierIDList > 0 then
      self.FollowRewardSys:RequestClaimRewards(TierIDList)
      return
    end
  end
  local RewardIdList = {}
  for _, Value in ipairs(self.RewardList) do
    table.insert(RewardIdList, Value.id)
  end
  local args = {ItemListIds = RewardIdList, CurClickIndex = Index}
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    Popup:OnShowPropsTips(args)
  end
end

function c_UMG_FollowReward_Main:BindEvent_List_SocialMedia_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  Index = Index + 1
  self.ItemList[Index] = Widget
  self:UpdataFollowRewardItem(Index)
  if not self.BtnOnClicked then
    self.BtnOnClicked = {}
  end
  self.BtnOnClicked[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_SocialMedia.OnReleased, self, self.OnClickedBtn, Index)
end

function c_UMG_FollowReward_Main:BindEvent_List_SocialMedia_BP_OnEntryReleased(Index, Widget, EntryControllerID)
  Index = Index + 1
  self.ItemList[Index] = nil
end

function c_UMG_FollowReward_Main:UpdataFollowRewardItem(Index)
  local Widget = self.ItemList[Index]
  if Widget and self.FollowChannelList[Index] then
    Widget.Txt_SocialMedia:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.FollowChannelList[Index].NameID))
    self:LoadIcon(self.FollowChannelList[Index].Icon, self, self.OnLoadImageIcon, Widget.Img_SocialMedia)
    local IsFollow = false
    if not self.IsReceivedAll or not self.IsAllToObtain then
      IsFollow = self.FollowRewardSys:IsFollowed(self.FollowChannelList[Index].ID)
    end
    Widget.Panel_Finish:SetVisibility(IsFollow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden)
  end
end

function c_UMG_FollowReward_Main:OnClickedBtn(_, Index)
  if not self:TryGetFollowRewardSys() then
    return
  end
  local ChannelConfig = self.FollowChannelList[Index]
  if not ChannelConfig then
    return
  end
  if not self.FollowRewardSys:IsFollowed(ChannelConfig.ID) then
    self.FollowRewardSys:ReportFollow(ChannelConfig.ID)
  end
  if not _SP.SPUtil.IsNullOrEmpty(ChannelConfig.URL) then
    UE.USPUIFunctionLibrary.LaunchURLByHeSDK(ChannelConfig.URL)
  elseif not _SP.SPUtil.IsNullOrEmpty(ChannelConfig.QRCodePicture) then
    local QRCodeController = self.ViewModel:GetWidgetLuaObject("UMG_FollowReward_QRCode")
    if QRCodeController then
      QRCodeController:SetChannelConfig(ChannelConfig)
      self.ViewModel:OpenWidget("UMG_FollowReward_QRCode")
    else
      _SP.Logger.LogWarn("c_UMG_FollowReward_Main:OnClickedBtn QRCode controller is nil")
    end
  end
end

function c_UMG_FollowReward_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  local System = self:GetSubModuleSystem("FollowRewardUI")
  if System then
    System:TryExitSystem()
  end
end

function c_UMG_FollowReward_Main:TryGetFollowRewardSys()
  if not self.FollowRewardSys then
    self.FollowRewardSys = self:GetOtherSubModule("FollowReward")
  end
  return self.FollowRewardSys
end

function c_UMG_FollowReward_Main:OnLoadImageIcon(Texture, ImgWidget)
  if Texture and ImgWidget then
    ImgWidget:SetBrushFromTexture(Texture)
  end
end

function c_UMG_FollowReward_Main.ParseIdNum(strs)
  if not strs or #strs <= 0 or type(strs[1]) ~= "string" then
    return nil
  end
  local str = strs[1]
  local idStr, numStr = string.match(str, "^%s*(%d+)%s*=%s*(%-?%d+)%s*$")
  if not idStr then
    return nil
  end
  local id = tonumber(idStr)
  local count = tonumber(numStr)
  if not id or not count then
    return nil
  end
  return {id = id, count = count}
end

return c_UMG_FollowReward_Main
