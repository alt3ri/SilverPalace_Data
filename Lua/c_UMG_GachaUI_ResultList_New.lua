local c_UMG_GachaUI_ResultList_New = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local RetainerDeferCVar = "Slate.DeferRetainedRenderingRenderThread"

function c_UMG_GachaUI_ResultList_New:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_ItemValue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.GachaResultModule = self.ParentSubModule
  self.GachaResultUISystem = self.GachaResultModule and self.GachaResultModule:GetGachaResultUISystem() or nil
  if not self.GachaResultUISystem then
    _SP.Logger.LogWarn("c_UMG_GachaUI_ResultList_New:OnInitialize: Cant find GachaResultUISystem! GachaResultUISystem is nil")
  end
  self.PopupModule = self:GetOtherSubModule("Popup")
  if not self.PopupModule then
    _SP.Logger.LogError("c_UMG_GachaUI_ResultList_New:OnInitialize PopupModule is nil!")
  end
  self.GachaResultItemList = {}
  self.TeamClickBind = {}
  self.AeamClickBind = {}
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not self.RedDotUIModule then
    _SP.Logger.LogError("c_UMG_GachaUI_ResultList_New:OnInitialize RedDotUIModule is nil")
  end
  self.ResultRedDotRegIDList = {}
  self:SetWidgetLuaBindingLocalizedText("Text_ItemValue_Text", 1970000031)
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Txt_Key_Text", 1000001025)
  self.AnimArgs = {}
  self.TabPatrolRewardClickBind = {}
  self._commonInEndHandleID = self:RegisterCommonInAnimationEndDelegate(self, self._OnCommonInAnimationEnd)
end

function c_UMG_GachaUI_ResultList_New:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.GachaResultItemList = nil
  for k, v in pairs(self.TeamClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.TeamClickBind = nil
  for k, v in pairs(self.AeamClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.AeamClickBind = nil
  self.GachaResultModule = nil
  self.GachaResultUISystem = nil
  self.AnimArgs = nil
  if self.TabPatrolRewardClickBind then
    for k, v in pairs(self.TabPatrolRewardClickBind) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    self.TabPatrolRewardClickBind = nil
  end
  self.PopupModule = nil
  _SP.Logger.LogWithGFrameNumber("c_UMG_GachaUI_ResultList_New:OnUnInitialize self.BDisableInput %s", tostring(self.BDisableInput))
  if self.BDisableInput then
    _SP.UIManager:EnableInput("c_UMG_GachaUI_ResultList_New")
    self.BDisableInput = false
  end
  if self._commonInEndHandleID then
    self:UnRegisterCommonInAnimationEndDelegate(self._commonInEndHandleID)
    self._commonInEndHandleID = nil
  end
end

function c_UMG_GachaUI_ResultList_New:OnShow()
  self:OnDisplayDrawResultList()
  self.BDisableInput = true
  _SP.Logger.LogWithGFrameNumber("c_UMG_GachaUI_ResultList_New:OnShow self.BDisableInput %s", tostring(self.BDisableInput))
  _SP.UIManager:DisableInput("c_UMG_GachaUI_ResultList_New")
end

function c_UMG_GachaUI_ResultList_New:OnHidden()
  _SP.Logger.LogWithGFrameNumber("c_UMG_GachaUI_ResultList_New:OnHidden self.BDisableInput %s", tostring(self.BDisableInput))
  if self.BDisableInput then
    _SP.UIManager:EnableInput("c_UMG_GachaUI_ResultList_New")
    self.BDisableInput = false
  end
  if self.RedDotUIModule then
    for k, v in pairs(self.ResultRedDotRegIDList) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(v)
      self.ResultRedDotRegIDList[k] = nil
    end
    self.RedDotUIModule:RemoveAllDynamicRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ObtainRareItem)
  end
end

function c_UMG_GachaUI_ResultList_New:GetIconByID(ItemID)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_GachaUI_ResultList_New : GetIconByID PlayerDetailDataModule is nil")
    return
  end
  local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if not ItemTableReader then
    _SP.Logger.LogWarn("c_UMG_GachaUI_ResultList_New : GetIconByID ItemTableReader is nil")
    return
  end
  if not ItemID then
    _SP.Logger.LogWarn("c_UMG_GachaUI_ResultList_New : GetIconByID ItemID is nil")
    return
  end
  local itemData = ItemTableReader:GetItemInfoById(ItemID)
  if _SP.SPUtil.CountTableNum(itemData) <= 0 then
    _SP.Logger.LogWarn("c_UMG_GachaUI_ResultList_New : GetIconByID itemData is nil ItemID: " .. ItemID)
    return
  end
  return itemData.Icon
end

function c_UMG_GachaUI_ResultList_New:_ProcessExtraAwardUI(Widget, ItemID, Count)
  ItemID = ItemID or -1
  Count = Count or -1
  Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.Img_ItemIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
  local Icon = self:GetIconByID(ItemID)
  if Icon then
    self.IconLoader:LoadIcon(Icon, self, self.OnLoadIconFinish, Widget.Img_ItemIcon)
  end
  Widget.Text_ItemValue:SetText(Count)
end

function c_UMG_GachaUI_ResultList_New:OnDisplayDrawResultList()
  if not self.GachaResultUISystem then
    _SP.Logger.LogWarn("c_UMG_GachaUI_ResultList_New:OnDisplayDrawResultList: self.GachaResultUISystem is nil")
    return
  end
  self.GachaResultItemList = self.GachaResultUISystem:GetGachaResultItemList()
  if not self.GachaResultItemList then
    _SP.Logger.LogWarn("c_UMG_GachaUI_ResultList_New:OnDisplayDrawResultList: Cant find GachaResultItemList! GachaResultItemList is nil")
    return
  end
  self.GachaHighestRare = self.GachaResultUISystem:GetGachaHighestRare()
  if not self.GachaHighestRare then
    _SP.Logger.LogWarn("c_UMG_GachaUI_ResultList_New:OnDisplayDrawResultList: Cant find GachaHighestRare! GachaHighestRare is nil")
    self.GachaHighestRare = _SP.DataManager.DataEnumTypeConfig.ItemRare.Purple
  end
  if self.GachaHighestRare >= _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold then
    self:PlayAnimation("GoldVibration")
  end
  local ItemListLen = #self.GachaResultItemList
  if self.GachaResultUISystem:IsSingleGacha() then
    _SP.Logger.LogWarn("c_UMG_GachaUI_ResultList_New:OnDisplayDrawResultList: ItemListLen ~= 10 ItemListLen: %s", ItemListLen)
    self.GachaResultUISystem:OnHiddenGachaCharacterMotiveList()
    return
  end
  self.ExtraAwardMap = {}
  self.ExtraAwardIDList = {}
  local ItemListIds = {}
  for Index = 1, #self.GachaResultItemList do
    local PreciousAwardData = self.GachaResultItemList[Index]
    if not PreciousAwardData then
      _SP.Logger.LogError("c_UMG_GachaUI_ResultList_New:OnDisplayDrawResultList PreciousAwardData is nil Index: %s", Index)
      return
    end
    if PreciousAwardData.ExtraAwardList then
      for i = 1, #PreciousAwardData.ExtraAwardList do
        local ExtraAward = PreciousAwardData.ExtraAwardList[i]
        if not self.ExtraAwardMap[ExtraAward.ItemID] then
          self.ExtraAwardMap[ExtraAward.ItemID] = ExtraAward.Count
        else
          self.ExtraAwardMap[ExtraAward.ItemID] = self.ExtraAwardMap[ExtraAward.ItemID] + ExtraAward.Count
        end
      end
    end
  end
  for ItemID in pairs(self.ExtraAwardMap) do
    self.ExtraAwardIDList[#self.ExtraAwardIDList + 1] = ItemID
  end
  table.sort(self.ExtraAwardIDList, function(a, b)
    return a < b
  end)
  if self.ExtraAwardIDList[1] then
    local ItemID = self.ExtraAwardIDList[1]
    local Count = self.ExtraAwardMap[ItemID]
    self:_ProcessExtraAwardUI(self.WidgetBP.ResultList_ICell_1, ItemID, Count)
    ItemListIds[#ItemListIds + 1] = ItemID
  else
    self.WidgetBP.ResultList_ICell_1:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.ExtraAwardIDList[2] then
    local ItemID = self.ExtraAwardIDList[2]
    local Count = self.ExtraAwardMap[ItemID]
    self:_ProcessExtraAwardUI(self.WidgetBP.ResultList_ICell_2, ItemID, Count)
    ItemListIds[#ItemListIds + 1] = ItemID
  else
    self.WidgetBP.ResultList_ICell_2:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  for i = 1, #self.GachaResultItemList do
    self:OnOpepartionPromptInitialized(i)
  end
  if self.ExtraAwardIDList[1] then
    if self.TabPatrolRewardClickBind[1] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabPatrolRewardClickBind[1])
    end
    self.TabPatrolRewardClickBind[1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.ResultList_ICell_1.Btn_ClickArea.OnClicked, self, self.OnTabPatrolBtnClicked, 1, ItemListIds)
  end
  if self.ExtraAwardIDList[2] then
    if self.TabPatrolRewardClickBind[2] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabPatrolRewardClickBind[2])
    end
    self.TabPatrolRewardClickBind[2] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.ResultList_ICell_2.Btn_ClickArea.OnClicked, self, self.OnTabPatrolBtnClicked, 2, ItemListIds)
  end
end

function c_UMG_GachaUI_ResultList_New:OnTabPatrolBtnClicked(DelegateID, Index, ItemListIds)
  if self.PopupModule then
    self.PopupModule:OnShowPropsTips({
      ItemListIds = ItemListIds,
      CurClickIndex = Index,
      isShowJumpLocked = true
    }, "c_UMG_GachaUI_ResultList_New")
  end
end

function c_UMG_GachaUI_ResultList_New:OnTeamClick(DelegateID, CharacterID)
end

function c_UMG_GachaUI_ResultList_New:OnAeamClick(DelegateID, MotiveID)
end

function c_UMG_GachaUI_ResultList_New:OnOpepartionPromptInitialized(Index)
  local ListItemWidget = self.WidgetBP["ResultList_Item_" .. Index]
  if not ListItemWidget then
    _SP.Logger.LogError("c_UMG_GachaUI_ResultList_New:OnOpepartionPromptInitialized ResultList_Item ListItemWidget is nil Index: %s", Index)
    return
  end
  local Widget = ListItemWidget.UMG_GachaUI_ResultList_Item_Frame
  if not Widget then
    _SP.Logger.LogError("c_UMG_GachaUI_ResultList_New:OnOpepartionPromptInitialized UMG_GachaUI_ResultList_Item_Frame Widget is nil Index: %s", Index)
    return
  end
  local PreciousAwardData = self.GachaResultItemList[Index]
  if not PreciousAwardData then
    _SP.Logger.LogError("c_UMG_GachaUI_ResultList_New:OnOpepartionPromptInitialized PreciousAwardData is nil Index: %s", Index)
    return
  end
  Widget.Btn_Card:SetVisibility(UE.ESlateVisibility.Collapsed)
  local CharacterID = PreciousAwardData.CharacterID
  local MotiveID = PreciousAwardData.MotiveID
  local RareType = 0
  if CharacterID > 0 then
    Widget.Switcher_Card:SetActiveWidgetIndex(1)
    local P_CharacterTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, CharacterID)
    if P_CharacterTableRow then
      RareType = P_CharacterTableRow.Rare_Type
      Widget.Img_Portrait_Character:SetVisibility(UE.ESlateVisibility.Collapsed)
      local player_detail_data = self:GetOtherSubModule("PlayerDetailDataModule")
      local portrait_path = nil ~= player_detail_data and player_detail_data:GetCharacterPortraitImgPathFromTable(CharacterID) or nil
      if portrait_path then
        self.IconLoader:LoadIcon(portrait_path, self, self.OnLoadIconFinish, Widget.Img_Portrait_Character)
      else
        _SP.Logger.LogCfgError("C_CharacterClientTable", CharacterID, nil, "c_UMG_GachaUI_ResultList_New:OnOpepartionPromptInitialized: Cant find C_CharacterClientTableRow! CharacterID:%d", CharacterID)
      end
    else
      _SP.Logger.LogCfgError("P_CharacterTable", CharacterID, nil, "c_UMG_GachaUI_ResultList_New:OnOpepartionPromptInitialized: Cant find P_CharacterTableRow! CharacterID:%d", CharacterID)
    end
    if self.TeamClickBind[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.TeamClickBind[Index])
      self.TeamClickBind[Index] = nil
    end
    self.TeamClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Card.OnClicked, self, self.OnTeamClick, CharacterID)
    ListItemWidget.Switcher_VX_Gold_B:SetActiveWidgetIndex(0)
    ListItemWidget.Switcher_VX_Gold_T:SetActiveWidgetIndex(0)
    ListItemWidget.Switcher_VX_Purple:SetActiveWidgetIndex(0)
    ListItemWidget.Switcher_VX_Purple_1:SetActiveWidgetIndex(0)
  elseif MotiveID > 0 then
    Widget.Switcher_Card:SetActiveWidgetIndex(0)
    local P_MotiveTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, MotiveID)
    if P_MotiveTableRow then
      RareType = P_MotiveTableRow.Rare
      Widget.Img_Portrait_Weapon:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Img_WeaponIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
      local C_MotiveTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MotiveTable, MotiveID)
      if C_MotiveTableRow then
        local player_detail_data = self:GetOtherSubModule("PlayerDetailDataModule")
        local portrait_path = nil ~= player_detail_data and player_detail_data:GetMotivePortraitPathByTableID(MotiveID) or ""
        if "" ~= portrait_path then
          self.IconLoader:LoadIcon(portrait_path, self, self._OnLoadIconAndTexture, Widget.Img_Portrait_Weapon)
        else
          _SP.Logger.LogCfgError("C_MotiveTable", MotiveID, "PortraitImgPath", "c_UMG_GachaUI_ResultList_New:OnOpepartionPromptInitialized: Cant find C_MotiveTableRow.PortraitImgPath! MotiveID:%d", MotiveID)
        end
        local surface_path = nil ~= player_detail_data and player_detail_data:GetMotiveSurfacePathByTableID(MotiveID) or ""
        if "" ~= surface_path then
          self.IconLoader:LoadIcon(surface_path, self, self.OnLoadIconFinish, Widget.Img_WeaponIcon)
        else
          _SP.Logger.LogCfgError("C_MotiveTable", MotiveID, "SurfacePath", "c_UMG_GachaUI_ResultList_New:OnOpepartionPromptInitialized: Cant find C_MotiveTableRow.SurfacePath! MotiveID:%d", MotiveID)
        end
      else
        _SP.Logger.LogCfgError("C_MotiveTable", MotiveID, nil, "c_UMG_GachaUI_ResultList_New:OnOpepartionPromptInitialized: Cant find C_MotiveTableRow! MotiveID:%d", MotiveID)
      end
    else
      _SP.Logger.LogCfgError("P_MotiveTable", MotiveID, nil, "c_UMG_GachaUI_ResultList_New:OnOpepartionPromptInitialized: Cant find P_MotiveTableRow! MotiveID:%d", MotiveID)
    end
    if self.AeamClickBind[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.AeamClickBind[Index])
      self.AeamClickBind[Index] = nil
    end
    self.AeamClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Card.OnClicked, self, self.OnAeamClick, MotiveID)
    ListItemWidget.Switcher_VX_Gold_B:SetActiveWidgetIndex(1)
    ListItemWidget.Switcher_VX_Gold_T:SetActiveWidgetIndex(1)
    ListItemWidget.Switcher_VX_Purple:SetActiveWidgetIndex(1)
    ListItemWidget.Switcher_VX_Purple_1:SetActiveWidgetIndex(1)
  else
    _SP.Logger.LogError("c_UMG_GachaUI_ResultList_New:OnOpepartionPromptInitialized: CharacterID:%s, MotiveID:%s", CharacterID, MotiveID)
    return
  end
  ListItemWidget:StopAllAnimations()
  ListItemWidget.VX_Blue:SetVisibility(UE.ESlateVisibility.Collapsed)
  ListItemWidget.Switcher_VX_Gold_B:SetVisibility(UE.ESlateVisibility.Collapsed)
  ListItemWidget.Switcher_VX_Gold_T:SetVisibility(UE.ESlateVisibility.Collapsed)
  ListItemWidget.Switcher_VX_Purple:SetVisibility(UE.ESlateVisibility.Collapsed)
  ListItemWidget.Switcher_VX_Purple_1:SetVisibility(UE.ESlateVisibility.Collapsed)
  if RareType <= _SP.DataManager.DataEnumTypeConfig.ItemRare.Blue then
    Widget.Switcher_BgQuality_B:SetActiveWidgetIndex(2)
    Widget.Switcher_BgQuality_T:SetActiveWidgetIndex(1)
    if CharacterID > 0 then
      Widget.Switcher_QualityBg:SetActiveWidgetIndex(4)
    else
      Widget.Switcher_QualityBg:SetActiveWidgetIndex(5)
    end
    Widget.UMG_Result_Level_4:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.UMG_Result_Level_5:SetVisibility(UE.ESlateVisibility.Collapsed)
    if self.GachaHighestRare >= _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold then
      if self.AnimArgs then
        self.AnimArgs.WidgetBP = ListItemWidget
        self.AnimArgs.AnimationName = "Blue_In"
        self:PlayUserWidgetAnimation(self.AnimArgs)
        self.AnimArgs.WidgetBP = Widget
        self.AnimArgs.AnimationName = "Blue_In"
        self:PlayUserWidgetAnimation(self.AnimArgs)
      else
        _SP.Logger.LogError("c_UMG_GachaUI_ResultList_New:OnOpepartionPromptInitialized: self.AnimArgs is nil")
      end
    end
    ListItemWidget.VX_Blue:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  elseif RareType <= _SP.DataManager.DataEnumTypeConfig.ItemRare.Purple then
    Widget.Switcher_BgQuality_B:SetActiveWidgetIndex(1)
    Widget.Switcher_BgQuality_T:SetActiveWidgetIndex(1)
    if CharacterID > 0 then
      Widget.Switcher_QualityBg:SetActiveWidgetIndex(2)
    else
      Widget.Switcher_QualityBg:SetActiveWidgetIndex(3)
    end
    Widget.UMG_Result_Level_4:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.UMG_Result_Level_5:SetVisibility(UE.ESlateVisibility.Collapsed)
    if self.GachaHighestRare >= _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold then
      if self.AnimArgs then
        self.AnimArgs.WidgetBP = ListItemWidget
        self.AnimArgs.AnimationName = "Purple_In"
        self:PlayUserWidgetAnimation(self.AnimArgs)
        self.AnimArgs.WidgetBP = Widget
        self.AnimArgs.AnimationName = "Purple_In"
        self:PlayUserWidgetAnimation(self.AnimArgs)
      else
        _SP.Logger.LogError("c_UMG_GachaUI_ResultList_New:OnOpepartionPromptInitialized: self.AnimArgs is nil")
      end
    end
    ListItemWidget.Switcher_VX_Purple:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    ListItemWidget.Switcher_VX_Purple_1:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  elseif RareType >= _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold then
    Widget.Switcher_BgQuality_B:SetActiveWidgetIndex(0)
    Widget.Switcher_BgQuality_T:SetActiveWidgetIndex(0)
    if CharacterID > 0 then
      Widget.Switcher_QualityBg:SetActiveWidgetIndex(0)
    else
      Widget.Switcher_QualityBg:SetActiveWidgetIndex(1)
    end
    Widget.UMG_Result_Level_4:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.UMG_Result_Level_5:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self:PlayAnimation("ZOrder_" .. Index)
    if self.GachaHighestRare >= _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold then
      if self.AnimArgs then
        self.AnimArgs.WidgetBP = ListItemWidget
        self.AnimArgs.AnimationName = "Gold_In"
        self:PlayUserWidgetAnimation(self.AnimArgs)
        self.AnimArgs.WidgetBP = Widget
        self.AnimArgs.AnimationName = "Gold_In"
        self:PlayUserWidgetAnimation(self.AnimArgs)
      else
        _SP.Logger.LogError("c_UMG_GachaUI_ResultList_New:OnOpepartionPromptInitialized: self.AnimArgs is nil")
      end
    end
    ListItemWidget.Switcher_VX_Gold_B:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    ListItemWidget.Switcher_VX_Gold_T:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if PreciousAwardData.IsNew and self.RedDotUIModule then
    if not Widget.UMG_Common_RedDot then
      _SP.Logger.LogWarn("c_UMG_GachaUI_ResultList_New:OnOpepartionPromptInitialized UMG_Common_RedDot widget is nil, Index:%s", tostring(Index))
    else
      local DynamicId = CharacterID > 0 and CharacterID or MotiveID
      self.ResultRedDotRegIDList[Index] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ObtainRareItem, Widget.UMG_Common_RedDot, DynamicId)
      self.RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ObtainRareItem, DynamicId, true)
    end
  end
  if PreciousAwardData.ConvertAwardList and PreciousAwardData.ConvertAwardList[1] then
    Widget.UMG_ReturnAwake:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.SPText_Convert:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.UMG_ReturnAwake.Img_ItemIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
    local Icon = self:GetIconByID(PreciousAwardData.ConvertAwardList[1].ItemID)
    if Icon then
      self.IconLoader:LoadIcon(Icon, self, self.OnLoadIconFinish, Widget.UMG_ReturnAwake.Img_ItemIcon)
    end
    Widget.UMG_ReturnAwake.Text_ItemValue:SetText(PreciousAwardData.ConvertAwardList[1].Count)
    Widget.SPText_Convert:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1970000014))
  else
    Widget.UMG_ReturnAwake:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.SPText_Convert:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_GachaUI_ResultList_New:OnLoadIconFinish(Texture, Widget)
  if not Texture then
    return
  end
  Widget:SetBrushFromTexture(Texture)
  Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_GachaUI_ResultList_New:_OnLoadIconAndTexture(Image, widget)
  if Image and widget then
    widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local ImageMaterial = widget:GetDynamicMaterial()
    if ImageMaterial then
      ImageMaterial:SetTextureParameterValue("BaseColorTexture", Image)
    end
  end
end

function c_UMG_GachaUI_ResultList_New:BindEvent_UMG_Common_Top_OnlyClose_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  if self.GachaResultUISystem then
    self.GachaResultUISystem:OnHiddenGachaCharacterMotiveList()
  else
    _SP.Logger.LogError("c_UMG_GachaUI_ResultList_New:BindEvent_UMG_Common_Top_OnlyClose_UMG_Common_Btn_CloseGroup_ButtonClickedEvent: self.GachaResultUISystem is nil")
  end
end

function c_UMG_GachaUI_ResultList_New:BindEvent_Btn_BgClose_OnClicked()
  if self.GachaResultUISystem then
    self.GachaResultUISystem:OnHiddenGachaCharacterMotiveList()
  else
    _SP.Logger.LogError("c_UMG_GachaUI_ResultList_New:BindEvent_Btn_BgClose_OnClicked: self.GachaResultUISystem is nil")
  end
end

function c_UMG_GachaUI_ResultList_New:OnCommonInEnableInput()
  _SP.Logger.LogWithGFrameNumber("c_UMG_GachaUI_ResultList_New:OnCommonInEnableInput self.BDisableInput %s", tostring(self.BDisableInput))
  if self.BDisableInput then
    _SP.UIManager:EnableInput("c_UMG_GachaUI_ResultList_New")
    self.BDisableInput = false
  end
end

function c_UMG_GachaUI_ResultList_New:_OnCommonInAnimationEnd()
  _SP.Logger.LogWithGFrameNumber("c_UMG_GachaUI_ResultList_New:_OnCommonInAnimationEnd self.BDisableInput %s", tostring(self.BDisableInput))
  if self.BDisableInput then
    _SP.UIManager:EnableInput("c_UMG_GachaUI_ResultList_New")
    self.BDisableInput = false
  end
end

function c_UMG_GachaUI_ResultList_New:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
    self.bExitFromKey = true
    self:BindEvent_UMG_Common_Top_OnlyClose_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
    return true
  end
  return false
end

return c_UMG_GachaUI_ResultList_New
