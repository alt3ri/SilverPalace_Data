local c_UMG_Intelligence_Center_Game_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local DefaultEntrySlotTag = "UMG_IntelEntry_Empty_C"
local EntryAvatarMaxCount = 3
local EntryAvatarHeadIndex = 0
local EntryAvatarAbbreviateIndex = 1
local EntrySelectAnimationName = "Select"
local EntryUnSelectAnimationName = "UnSelect"
local EntryItemMaxCount = 3
local ItemQualityBgPath = {
  "/Game/UI/Common/Atlas/Sprites/CommonSubModule/IntelligenceCenter/IntelligenceEntrance_Game/T_Intelligence_Item_Quality_1.T_Intelligence_Item_Quality_1",
  "/Game/UI/Common/Atlas/Sprites/CommonSubModule/IntelligenceCenter/IntelligenceEntrance_Game/T_Intelligence_Item_Quality_2.T_Intelligence_Item_Quality_2",
  "/Game/UI/Common/Atlas/Sprites/CommonSubModule/IntelligenceCenter/IntelligenceEntrance_Game/T_Intelligence_Item_Quality_3.T_Intelligence_Item_Quality_3",
  "/Game/UI/Common/Atlas/Sprites/CommonSubModule/IntelligenceCenter/IntelligenceEntrance_Game/T_Intelligence_Item_Quality_4.T_Intelligence_Item_Quality_4",
  "/Game/UI/Common/Atlas/Sprites/CommonSubModule/IntelligenceCenter/IntelligenceEntrance_Game/T_Intelligence_Item_Quality_5.T_Intelligence_Item_Quality_5"
}

local function SetEntryAvatarVisible(AvatarWidget, bVisible)
  if AvatarWidget then
    AvatarWidget:SetVisibility(bVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
end

local function GetSafeListItem(List, LuaItemIndex)
  if type(List) ~= "table" or type(LuaItemIndex) ~= "number" then
    return nil
  end
  if LuaItemIndex < 1 or LuaItemIndex > #List then
    return nil
  end
  return List[LuaItemIndex]
end

local function PlayEntrySlotAnimation(ItemWidget, AnimationName)
  if not ItemWidget or not ItemWidget.Slot_Entry then
    return
  end
  local EntrySlotWidget = ItemWidget.Slot_Entry:GetActiveChildWidget()
  if not EntrySlotWidget then
    return
  end
  local Animation = EntrySlotWidget[AnimationName]
  if Animation then
    EntrySlotWidget:PlayAnimation(Animation)
  end
end

function c_UMG_Intelligence_Center_Game_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Game_Info_UMG_Collection_Switcher_Collection_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Game_Info_Btn_To_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Game_Info_Txt_Game_Describe_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Game_Info_Txt_Reward_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Game_Info_Txt_Avatar_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Game_Info_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Game_Info_Btn_To_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Game_Info_Btn_To_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.Bind_List = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Game.BP_OnEntryInitialized, self, self.RefreshListItem)
  self.Bind_ListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Game.BP_OnEntryReleased, self, self.ReleasedListItem)
  self.Bind_InfoCharList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.Game_Info.List_Character.BP_OnEntryInitialized, self, self.RefreshInfoCharList)
  self.Bind_InfoCharListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.Game_Info.List_Character.BP_OnEntryReleased, self, self.ReleasedInfoCharList)
  self.Bind_InfoRewardList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.Game_Info.List_Reward.BP_OnEntryInitialized, self, self.RefreshInfoRewardList)
  self.Bind_InfoRewardListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.Game_Info.List_Reward.BP_OnEntryReleased, self, self.ReleasedInfoRewardList)
  self.WidgetBP.Game_Info:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.Data_Module = self:GetOtherSubModule("IntelCenter")
  self.SysGameMainUI = self:GetSubModuleSystem("SysGameMainUI")
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  if self.Data_Module ~= nil then
    self.GameplayEntryDataList = self.Data_Module:GetGameplayEntryDataList()
  else
    self.GameplayEntryDataList = {}
  end
  self.Popup = self:GetOtherSubModule("Popup")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.Bind_ItemClick = {}
  self.Bind_RewardClick = {}
  self.Bind_EntryItemClick = {}
  self.RedDotRegisterIdList = {}
end

function c_UMG_Intelligence_Center_Game_Main:OnUnInitialize()
  self:ClearGameplayEntryRedDotBindings()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.Bind_List then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_List)
  end
  if self.Bind_ListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ListReleased)
  end
  if self.Bind_InfoCharList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_InfoCharList)
  end
  if self.Bind_InfoCharListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_InfoCharListReleased)
  end
  if self.Bind_InfoRewardList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_InfoRewardList)
  end
  if self.Bind_InfoRewardListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_InfoRewardListReleased)
  end
  for _, v in pairs(self.Bind_ItemClick) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.Bind_ItemClick = nil
  for _, v in pairs(self.Bind_RewardClick) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.Bind_RewardClick = nil
  for _, v in pairs(self.Bind_EntryItemClick) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.Bind_EntryItemClick = nil
end

function c_UMG_Intelligence_Center_Game_Main:OnShow()
  self:InitTrans()
  self.Bind_SystemFunctionUnlock = _SP.SystemFunctionController:RegisterOnSystemFunctionUnlock(self, self.OnSystemFunctionUnlockStateChanged)
  local TabLen = _SP.CountOfTableValue(self.GameplayEntryDataList)
  self.CurSelectedIndexN = TabLen > 0 and 1 or nil
  self.WidgetBP.List_Game:BP_SetListItems(TabLen)
  local SubModule = self.ParentSubModule
  if nil ~= SubModule then
    local event_data = SubModule:BorrowReportTable()
    if nil ~= event_data then
      SubModule:ReportIntelCenter_EnterAction("Click", "Intel_Center_Game", "Intel_Center_Game_Enter", event_data)
    end
  end
end

function c_UMG_Intelligence_Center_Game_Main:InitTrans()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1890000055)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", 1890000053)
  self:SetWidgetLuaBindingLocalizedText("Game_Info_Txt_Avatar_Text", 1890000068)
  self:SetWidgetLuaBindingLocalizedText("Game_Info_Txt_Reward_Text", 1890000069)
  self:SetWidgetLuaBindingLocalizedText("Game_Info_Btn_To_Text_Info_Text", 1890000070)
end

function c_UMG_Intelligence_Center_Game_Main:OnHidden()
  local SubModule = self.ParentSubModule
  if nil ~= SubModule then
    local event_data = SubModule:BorrowReportTable()
    if nil ~= event_data then
      SubModule:ReportIntelCenter_LeaveAction("Click", "Intel_Center_Game", "Intel_Center_Game_Leave", event_data)
    end
  end
  self:ClearGameplayEntryRedDotBindings()
end

function c_UMG_Intelligence_Center_Game_Main:ClearGameplayEntryRedDotBindings()
  if self.Bind_SystemFunctionUnlock ~= nil then
    _SP.SystemFunctionController:UnRegisterOnSystemFunctionUnlock(self.Bind_SystemFunctionUnlock)
    self.Bind_SystemFunctionUnlock = nil
  end
  for _, registerIdList in pairs(self.RedDotRegisterIdList) do
    for _, registerId in pairs(registerIdList) do
      self.ParentSubModule.RedDotUI:UnRegisterRedDotWidgetByRegisterID(registerId)
    end
  end
  _SP.SPUtil.ResetTable(self.RedDotRegisterIdList)
end

function c_UMG_Intelligence_Center_Game_Main:GetTabInfoByIndex(LuaItemIndex)
  return GetSafeListItem(self.GameplayEntryDataList, LuaItemIndex)
end

function c_UMG_Intelligence_Center_Game_Main:OnSystemFunctionUnlockStateChanged(SystemFunctionType)
  for LuaItemIndex, Info in ipairs(self.GameplayEntryDataList) do
    if Info:GetSystemFunctionType() == SystemFunctionType then
      local ItemIndex = LuaItemIndex - 1
      local ItemWidget = self.WidgetBP.List_Game:GetEntryWidgetFromItem(ItemIndex)
      if ItemWidget then
        self:RefreshListItem(nil, ItemIndex, ItemWidget)
      end
    end
  end
end

function c_UMG_Intelligence_Center_Game_Main:EnterCurGameUI(LuaItemIndex)
  local Info = self:GetTabInfoByIndex(LuaItemIndex)
  if not Info then
    return
  end
  local JumpID = Info:GetJumpID()
  _SP.SystemFunctionController:ExecuteSystemJump(JumpID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
end

function c_UMG_Intelligence_Center_Game_Main:RefreshEntryAvatarList(AvatarEntryWidget, CharTab)
  if not AvatarEntryWidget then
    return
  end
  local CharTabLen = #CharTab
  if AvatarEntryWidget.Avatar then
    AvatarEntryWidget.Avatar:SetVisibility(CharTabLen > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  for AvatarIndex = 1, EntryAvatarMaxCount do
    local AvatarWidget = AvatarEntryWidget["Avatar_" .. AvatarIndex]
    if AvatarWidget then
      local CharId = GetSafeListItem(CharTab, AvatarIndex)
      local bShowAbbreviate = AvatarIndex == EntryAvatarMaxCount and CharTabLen > EntryAvatarMaxCount
      if bShowAbbreviate then
        SetEntryAvatarVisible(AvatarWidget, true)
        AvatarWidget.Sw_Avatar:SetActiveWidgetIndex(EntryAvatarAbbreviateIndex)
        AvatarWidget.Txt_Abbreviate:SetText("+" .. CharTabLen - EntryAvatarMaxCount + 1)
      elseif CharId then
        SetEntryAvatarVisible(AvatarWidget, true)
        AvatarWidget.Sw_Avatar:SetActiveWidgetIndex(EntryAvatarHeadIndex)
        _SP.UIManager.UIIconManager:LoadCharacterHeadIcon(CharId, self, self.OnLoadAvatarIcon, AvatarWidget.Img_Head, nil)
      else
        SetEntryAvatarVisible(AvatarWidget, false)
      end
    end
  end
end

function c_UMG_Intelligence_Center_Game_Main:RefreshEntryItemList(EntryWidget, RewardTb, IsUnlock, LuaItemIndex)
  if not EntryWidget or not EntryWidget.Item then
    return
  end
  if 0 == #RewardTb then
    EntryWidget.Item:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  EntryWidget.Avatar:SetVisibility(UE.ESlateVisibility.Collapsed)
  EntryWidget.Item:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  for i = 1, EntryItemMaxCount do
    local ItemWidget = EntryWidget["Item_" .. i]
    local bShowItem = false
    local RewardId, ItemData, BindKey
    if not ItemWidget or i > #RewardTb then
    else
      RewardId = GetSafeListItem(RewardTb, i)
      if not RewardId then
      else
        ItemData = self.ItemTableReader:GetItemInfoById(RewardId)
        if not ItemData then
        else
          self.IconLoader:LoadIcon(ItemQualityBgPath[ItemData.Rare], self, self.OnLoadItemImg, ItemWidget.Img_Quality)
          self.IconLoader:LoadIcon(ItemData.Icon, self, self.OnLoadItemImg, ItemWidget.Img_Icon)
          SetEntryAvatarVisible(ItemWidget.Img_Lock, not IsUnlock)
          BindKey = LuaItemIndex .. "_" .. i
          if self.Bind_EntryItemClick[BindKey] then
            _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_EntryItemClick[BindKey])
            self.Bind_EntryItemClick[BindKey] = nil
          end
          self.Bind_EntryItemClick[BindKey] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemWidget.Btn_Click.OnClicked, self, self.OnClicked_RewardItem, i, RewardTb)
          bShowItem = true
        end
      end
    end
    SetEntryAvatarVisible(ItemWidget, bShowItem)
  end
end

function c_UMG_Intelligence_Center_Game_Main:RefreshListItemSelectedState(LuaItemIndex, ItemWidget)
  local bSelected = self.CurSelectedIndexN == LuaItemIndex
  ItemWidget.bSelected = bSelected
  local AnimationName = bSelected and EntrySelectAnimationName or EntryUnSelectAnimationName
  PlayEntrySlotAnimation(ItemWidget, AnimationName)
end

function c_UMG_Intelligence_Center_Game_Main:PlayListItemSelectedAnimation(LuaItemIndex, bSelected)
  if not LuaItemIndex then
    return
  end
  local ItemWidget = self.WidgetBP.List_Game:GetEntryWidgetFromItem(LuaItemIndex - 1)
  if ItemWidget then
    ItemWidget.bSelected = bSelected
  end
  local AnimationName = bSelected and EntrySelectAnimationName or EntryUnSelectAnimationName
  PlayEntrySlotAnimation(ItemWidget, AnimationName)
end

function c_UMG_Intelligence_Center_Game_Main:RefreshListItem(delegateID, ItemIndex, ItemWidget)
  local LuaItemIndex = ItemIndex + 1
  self:ReleasedListItem(delegateID, ItemIndex, ItemWidget)
  local Info = self:GetTabInfoByIndex(LuaItemIndex)
  if not Info then
    return
  end
  local SystemFunctionType = Info:GetSystemFunctionType()
  ItemWidget.Slot_Entry:SetActiveByTag(Info:GetSlotTagName() or DefaultEntrySlotTag)
  local EntrySlotWidget = ItemWidget.Slot_Entry:GetActiveChildWidget()
  local TitleText = _SP.MultiLanguageManager:GetLanguageTransData(Info:GetTitle())
  ItemWidget.Txt_Name:SetText(TitleText)
  local IsUnlock = nil == SystemFunctionType or _SP.SystemFunctionController:IsSystemFunctionUnlock(SystemFunctionType)
  local Vis_Lock = IsUnlock and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  if EntrySlotWidget.Img_Lock then
    EntrySlotWidget.Img_Lock:SetVisibility(Vis_Lock)
  end
  local CharTab = Info:GetRecommendedCharacterID() or {}
  self:RefreshEntryAvatarList(ItemWidget, CharTab)
  local RewardTab = Info:GetPreviewAwardItemID() or {}
  self:RefreshEntryItemList(ItemWidget, RewardTab, IsUnlock, LuaItemIndex)
  self.Bind_ItemClick[LuaItemIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemWidget.Btn_GameEntry.OnClicked, self, self.OnClicked_Item, LuaItemIndex)
  if nil ~= SystemFunctionType and IsUnlock then
    self.RedDotRegisterIdList[LuaItemIndex] = {
      Unlock = self.ParentSubModule.RedDotUI:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.IntelCenter_GameplayEntry_Unlock, EntrySlotWidget.UMG_Common_RedDot, SystemFunctionType),
      Reward = self.ParentSubModule.RedDotUI:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.IntelCenter_GameplayEntry_Reward, EntrySlotWidget.UMG_Common_RedDot, SystemFunctionType)
    }
  end
end

function c_UMG_Intelligence_Center_Game_Main:ReleasedListItem(delegateID, ItemIndex, ItemWidget)
  local LuaItemIndex = ItemIndex + 1
  if self.Bind_ItemClick[LuaItemIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ItemClick[LuaItemIndex])
    self.Bind_ItemClick[LuaItemIndex] = nil
  end
  if nil ~= self.RedDotRegisterIdList[LuaItemIndex] then
    for _, registerId in pairs(self.RedDotRegisterIdList[LuaItemIndex]) do
      self.ParentSubModule.RedDotUI:UnRegisterRedDotWidgetByRegisterID(registerId)
    end
    self.RedDotRegisterIdList[LuaItemIndex] = nil
  end
end

function c_UMG_Intelligence_Center_Game_Main:OnClicked_Item(delegateID, LuaItemIndex)
  local Info = self:GetTabInfoByIndex(LuaItemIndex)
  if not Info then
    return
  end
  local SystemFunctionType = Info:GetSystemFunctionType()
  local SubModule = self.ParentSubModule
  if nil ~= SystemFunctionType and nil ~= SubModule then
    SubModule.RedDotUI:MarkUnlockFeatureSystemFunctionRedDotRead(SystemFunctionType)
  end
  local game_id = Info:GetID()
  if nil ~= SubModule and nil ~= game_id then
    local event_data = SubModule:BorrowReportTable()
    if nil ~= event_data then
      event_data.game_id = game_id
      SubModule:ReportIntelCenter("Click", "Intel_Center_Game", "Intel_Center_View_Detail", event_data)
    end
  end
  if nil ~= SystemFunctionType and not _SP.SystemFunctionController:IsSystemFunctionUnlock(SystemFunctionType) and nil ~= self.Popup then
    self.Popup:ShowToastWidgetByID(1000012137)
  else
    self:EnterCurGameUI(LuaItemIndex)
  end
end

function c_UMG_Intelligence_Center_Game_Main:UpdateDetailInfoUI(itemIndexN, info)
  local ItemInfo = info
  if not ItemInfo then
    ItemInfo = self:GetTabInfoByIndex(itemIndexN)
    if not ItemInfo then
      return
    end
  end
  self.CurSelectedIndexN = itemIndexN
  self:SetWidgetLuaBindingLocalizedText("Game_Info_Txt_Title_Text", ItemInfo:GetTitle())
  self:SetWidgetLuaBindingLocalizedText("Game_Info_Txt_Game_Describe_Text", ItemInfo:GetDescription())
  local BannerPath = ItemInfo:GetBannerPath()
  if BannerPath then
    self.IconLoader:LoadIcon(BannerPath, self, self.OnLoadInfoBg)
  end
  local CharTab = ItemInfo:GetRecommendedCharacterID() or {}
  local RewardTab = ItemInfo:GetPreviewAwardItemID() or {}
  self.WidgetBP.Game_Info.List_Character:BP_SetListItems(#CharTab)
  self.WidgetBP.Game_Info.List_Reward:BP_SetListItems(#RewardTab)
  local ActiveWidgetIndex = 0
  if ItemInfo:IsFavorite() then
    ActiveWidgetIndex = 1
  end
  self:SetWidgetLuaBindingValue("Game_Info_UMG_Collection_Switcher_Collection_ActiveWidgetIndex", ActiveWidgetIndex)
  self:SetWidgetLuaBindingValue("Game_Info_Btn_To_Visibility", ItemInfo:IsUnlock() and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Game_Info:PlayAnimation(self.WidgetBP.Game_Info.Common_In)
end

function c_UMG_Intelligence_Center_Game_Main:RefreshInfoCharList(delegateID, itemIndex, itemWidget)
  local LuaItemIndex = itemIndex + 1
  local ItemInfo = self:GetTabInfoByIndex(self.CurSelectedIndexN)
  if not ItemInfo then
    return
  end
  local CharTab = ItemInfo:GetRecommendedCharacterID() or {}
  local CharId = GetSafeListItem(CharTab, LuaItemIndex)
  if not CharId then
    return
  end
  _SP.UIManager.UIIconManager:LoadCharacterHeadIcon(CharId, self, self.OnLoadAvatarIcon, itemWidget.Image_PlayerHead, "BaseTexture")
end

function c_UMG_Intelligence_Center_Game_Main:ReleasedInfoCharList(delegateID, itemIndex, itemWidget)
end

function c_UMG_Intelligence_Center_Game_Main:RefreshInfoRewardList(delegateID, itemIndex, itemWidget)
  local LuaItemIndex = itemIndex + 1
  local ItemInfo = self:GetTabInfoByIndex(self.CurSelectedIndexN)
  if not ItemInfo then
    return
  end
  local RewardTab = ItemInfo:GetPreviewAwardItemID() or {}
  local RewardId = GetSafeListItem(RewardTab, LuaItemIndex)
  if not RewardId then
    return
  end
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, itemWidget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardId, nil, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
  if self.Bind_RewardClick[LuaItemIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_RewardClick[LuaItemIndex])
    self.Bind_RewardClick[LuaItemIndex] = nil
  end
  self.Bind_RewardClick[LuaItemIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_ClickArea.OnClicked, self, self.OnClicked_RewardItem, LuaItemIndex, RewardTab)
end

function c_UMG_Intelligence_Center_Game_Main:ReleasedInfoRewardList(delegateID, itemIndex, itemWidget)
  local LuaItemIndex = itemIndex + 1
  if self.Bind_RewardClick[LuaItemIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_RewardClick[LuaItemIndex])
    self.Bind_RewardClick[LuaItemIndex] = nil
  end
end

function c_UMG_Intelligence_Center_Game_Main:OnClicked_RewardItem(delegateID, LuaItemIndex, RewardTab)
  _SP.Logger.Log("c_UMG_Intelligence_Center_Game_Main:OnClicked_RewardItem", LuaItemIndex)
  if not self.Popup then
    return
  end
  local args = {
    ItemListIds = RewardTab,
    CurClickIndex = LuaItemIndex or 1
  }
  self.Popup:OnShowPropsTips(args, "IntelligenceCenterReward")
end

function c_UMG_Intelligence_Center_Game_Main:BindEvent_Game_Info_UMG_Collection_Btn_Collection_OnClicked()
  _SP.Logger.Log("c_UMG_Intelligence_Center_Game_Main:BindEvent_Game_Info_UMG_Collection_Btn_Collection_OnClicked")
  if not self.Data_Module then
    return
  end
  local Info = self:GetTabInfoByIndex(self.CurSelectedIndexN)
  if not Info then
    return
  end
  local entry_id = Info:GetID()
  local is_add = not Info:IsFavorite()
  local SubModule = self.ParentSubModule
  if nil ~= SubModule then
    local event_data = SubModule:BorrowReportTable()
    if nil ~= event_data then
      event_data.game_id = entry_id
      SubModule:ReportIntelCenter("User_Event", "Intel_Center_Game", is_add and "Intel_Center_Favorite_Play" or "Intel_Center_UnFavorite_Play", event_data)
    end
  end
  self.Data_Module:Request_FavoriteChange(entry_id, is_add)
end

function c_UMG_Intelligence_Center_Game_Main:BindEvent_Game_Info_Btn_To_ButtonClickedEvent()
  _SP.Logger.Log("c_UMG_Intelligence_Center_Game_Main:BindEvent_Game_Info_Btn_To_ButtonClickedEvent")
  local SubModule = self.ParentSubModule
  if nil ~= SubModule and nil ~= self.CurSelectedIndexN then
    local Info = self:GetTabInfoByIndex(self.CurSelectedIndexN)
    if nil ~= Info then
      local SystemFunctionType = Info:GetSystemFunctionType()
      if nil ~= SystemFunctionType then
        self.ParentSubModule.RedDotUI:MarkUnlockFeatureSystemFunctionRedDotRead(SystemFunctionType)
      end
      local game_id = Info:GetID()
      if nil ~= game_id then
        local event_data = SubModule:BorrowReportTable()
        if nil ~= event_data then
          event_data.game_id = game_id
          SubModule:ReportIntelCenter("Click", "Intel_Center_Game", "Go_To_Click", event_data)
        end
      end
    end
  end
  self:EnterCurGameUI(self.CurSelectedIndexN)
end

function c_UMG_Intelligence_Center_Game_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  if self.SysGameMainUI then
    self.SysGameMainUI:TryExitSystem()
  end
end

function c_UMG_Intelligence_Center_Game_Main:OnLoadAvatarIcon(Texture, ImgWidget, MaterialName)
  if not Texture or not ImgWidget then
    return
  end
  local ImgWidgetM = ImgWidget:GetDynamicMaterial()
  if ImgWidgetM and MaterialName then
    ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
  else
    ImgWidget:SetBrushFromTexture(Texture)
  end
end

function c_UMG_Intelligence_Center_Game_Main:OnLoadInfoBg(IconAsset)
  if not IconAsset then
    return
  end
  self.WidgetBP.Game_Info.Img_Game_Icon:SetBrushFromTexture(IconAsset)
end

function c_UMG_Intelligence_Center_Game_Main:OnLoadItemImg(IconAsset, ImgWidget)
  if not (IconAsset and ImgWidget) or not ImgWidget.SetBrushFromTexture then
    return
  end
  ImgWidget:SetBrushFromTexture(IconAsset)
end

return c_UMG_Intelligence_Center_Game_Main
