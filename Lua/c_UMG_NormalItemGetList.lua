local HasEntries_Base = require("Global.GlobalSystem.UIManager.ActionBar.lt_UMG_ActionBar_Gamepad").HasEntries_Base
local c_UMG_NormalItemGetList = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_NormalItemGetList:OnInitialize()
  self.ItemGetSystem = self.ParentSubModule.SubSystems.NormalItemGet
  self.ItemGetSystem.OnGetItemEvent:Bind(self, self.OnGetItem)
  self.ItemGetSystem.OnAnimOutBegin_Event:Bind(self, self.OnAnimBegin)
  if self.WidgetBP.UniFallView then
    self.UniFallViewInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnEntryInitialized_UniFallView)
  end
  self.IconLoad = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.UniFallViewInfoList = {}
  self.MaxDisplayCount = self.ParentSubModule.SubModuleConfig.MaxDisplayCount
  self.CutTopDisplayIndex = 1
end

function c_UMG_NormalItemGetList:OnUnInitialize()
  self.ItemGetSystem.OnGetItemEvent:UnBind()
  self.ItemGetSystem.OnAnimOutBegin_Event:UnBind()
  if self.IconLoad then
    self.IconLoad:UnInitializeIconLoader()
    self.IconLoad = nil
  end
  if self.UniFallViewInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewInitHandle)
    self.UniFallViewInitHandle = nil
  end
end

function c_UMG_NormalItemGetList:OnShow()
end

function c_UMG_NormalItemGetList:OnHidden()
  self.UniFallViewInfoList = {}
  self.CutTopDisplayIndex = 1
end

function c_UMG_NormalItemGetList:OnEntryInitialized_UniFallView(_DelegateID, Index, Widget)
  _SP.Logger.Log(table.concat({
    "[NormalItemGet] c_UMG_NormalItemGetList OnEntryInitialized_UniFallView  ",
    tostring(Index + 1),
    tostring(self.CutTopDisplayIndex)
  }))
  local ItemInfo = self.UniFallViewInfoList[Index + self.CutTopDisplayIndex]
  if ItemInfo then
    Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget:SetRenderOpacity(1)
    self:ShowWidgetInfo(ItemInfo, Widget)
    Widget:PlayAnimation(Widget.AnimIn)
  else
    Widget:SetRenderOpacity(0)
    Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_NormalItemGetList:OnAnimBegin(Num)
  _SP.Logger.Log(table.concat({
    "[NormalItemGet] c_UMG_NormalItemGetList OnAnimBegin  ",
    tostring(Num)
  }))
  self.BeginAnimCount = math.min(Num, self.MaxDisplayCount)
  self.CutTopDisplayIndex = 1
end

function c_UMG_NormalItemGetList:OnAnimFinish()
  _SP.Logger.Log(table.concat({
    "[NormalItemGet] c_UMG_NormalItemGetList  UniFallView:OnAnimFinish   self.CutTopDisplayIndex",
    tostring(self.CutTopDisplayIndex),
    "   ",
    tostring(#self.UniFallViewInfoList)
  }))
  for i = 1, self.BeginAnimCount do
    table.remove(self.UniFallViewInfoList, 1)
  end
  self.BeginAnimCount = 0
  self.CutTopDisplayIndex = 1
  self.WidgetBP.UniFallView:ClearItems()
  if #self.UniFallViewInfoList > 0 then
    self.WidgetBP.UniFallView:AddItems(#self.UniFallViewInfoList)
  end
end

function c_UMG_NormalItemGetList:ResetWidget(Widget)
  Widget:SetRenderTranslation(UE.FVector2D(0, 0))
end

function c_UMG_NormalItemGetList:OnGetItem(ItemInfo, Widget, bPlayAnim)
  if 6 ~= ItemInfo.ShowType then
    local InfoIndex = #self.UniFallViewInfoList or 0
    self.WidgetBP.UniFallView:AddItem()
    self.UniFallViewInfoList[InfoIndex + 1] = ItemInfo
  end
end

function c_UMG_NormalItemGetList:ShowWidgetInfo(ItemInfo, Widget)
  if ItemInfo.NormalItemType == self.ParentSubModule.SubModuleConfig.NormalItemType.Item then
    self:ShowItemWidget(ItemInfo, Widget)
  elseif ItemInfo.NormalItemType == self.ParentSubModule.SubModuleConfig.NormalItemType.Affinity then
    self:ShowAffinityWidget(ItemInfo, Widget)
  end
end

function c_UMG_NormalItemGetList:ShowItemWidget(ItemInfo, Widget)
  Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget:SetRenderTranslation(UE.FVector2D(0, 0))
  ItemInfo.Rare = ItemInfo.Rare or 1
  local BgLevel = 2
  if 5 == ItemInfo.Rare then
    BgLevel = 0
  elseif 4 == ItemInfo.Rare then
    BgLevel = 1
  end
  Widget.WidgetSwitcher_Decorate:SetActiveWidgetIndex(BgLevel)
  local QualityIndex = 5 - ItemInfo.Rare
  Widget.WS_Quality:SetActiveWidgetIndex(QualityIndex)
  if not ItemInfo.Name then
    _SP.Logger.LogError("c_UMG_NormalItemGetList:ShowItemWidget ItemInfo.Name is nil pls check")
    return
  end
  local bHasTranslated, itemName = _SP.UIUtil.GetStaticNameMaskText(Widget.TextBlock_ItemName, ItemInfo.Name)
  if not bHasTranslated then
    itemName = _SP.MultiLanguageManager:GetLanguageTransData(ItemInfo.Name)
  end
  local itemNum = ItemInfo.item_num
  local NumText = "x" .. tostring(itemNum)
  local IconPath = ItemInfo.Icon
  Widget.TextBlock_ItemName:SetText(itemName)
  Widget.TextBlock_ItemNum:SetText(NumText)
  self.IconLoad:LoadIcon(IconPath, self, self.OnLoadIcon, Widget, "Image_Icon")
end

function c_UMG_NormalItemGetList:ShowAffinityWidget(ItemInfo, Widget)
  Widget.WidgetSwitcher_Decorate:SetActiveWidgetIndex(1)
  Widget.WS_Quality:SetActiveWidgetIndex(1)
  local tipPath = ""
  local tipStr = ""
  if ItemInfo.bTeamTipsStyle then
    tipPath = "/Game/UI/Common/Atlas/Icon/Title/icon_title_partners.icon_title_partners"
    tipStr = _SP.MultiLanguageManager:GetLanguageTransData(1951000054)
    Widget.TextBlock_ItemNum:SetText(string.format("+%d", ItemInfo.TeamExpAddition))
  else
    local characterInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, ItemInfo.CharacterID)
    if not characterInfo then
      _SP.Logger.LogCfgError("C_CharacterClientTable", ItemInfo.CharacterID, nil, "c_UMG_AffinityUI_AddNotification:OnLoadData characterInfo is nil. characterID : %d", ItemInfo.CharacterID)
      return
    end
    local player_detail_data = self:GetOtherSubModule("PlayerDetailDataModule")
    tipPath = nil ~= player_detail_data and player_detail_data:GetCharacterHeadIconFromTable(ItemInfo.CharacterID) or nil
    local bHasTranslated, itemName = _SP.UIUtil.GetStaticNameMaskText(Widget.TextBlock_ItemName, characterInfo.Name)
    if not bHasTranslated then
      itemName = _SP.MultiLanguageManager:GetLanguageTransData(characterInfo.Name)
    end
    tipStr = string.gsub(_SP.MultiLanguageManager:GetLanguageTransData(1951000053), "{0}", itemName)
    Widget.TextBlock_ItemNum:SetText(string.format("+%d", ItemInfo.ExpAddition or ItemInfo.NewExp - ItemInfo.OldExp))
  end
  self.IconLoad:LoadIcon(tipPath, self, self.OnLoadIcon, Widget, "Image_Icon")
  Widget.TextBlock_ItemName:SetText(tipStr)
end

function c_UMG_NormalItemGetList:OnLoadIcon(Texture, Widget, ChildName)
  if Texture and Widget and ChildName then
    Widget[ChildName]:SetBrushFromTexture(Texture)
    Widget[ChildName]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

return c_UMG_NormalItemGetList
