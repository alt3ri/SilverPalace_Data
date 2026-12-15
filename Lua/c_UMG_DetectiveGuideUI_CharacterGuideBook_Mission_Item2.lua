local c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  if not self.BindUniFallViewItemInitID then
    self.BindUniFallViewItemInitID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryInitialized, self, self.UniFallView_Item_BP_OnEntryInitialized)
  end
  if not self.BindUniFallViewItemReleaseID then
    self.BindUniFallViewItemReleaseID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryReleased, self, self.UniFallView_Item_BP_OnEntryReleased)
  end
end

function c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2:OnUnInitialize()
  if self.BindUniFallViewItemInitID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindUniFallViewItemInitID)
    self.BindUniFallViewItemInitID = nil
  end
  if self.BindUniFallViewItemReleaseID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindUniFallViewItemReleaseID)
    self.BindUniFallViewItemReleaseID = nil
  end
  self:UnRegisterAllBtnBindEvent()
end

function c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2:OnShow()
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Txt_Key_Text", 1000001001)
end

function c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2:OnHidden()
end

function c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2:SetDevelopmentMaterial(IsCompleted, ItemDataList, TitleName)
  self:UnRegisterAllBtnBindEvent()
  if IsCompleted then
    self.WidgetBP.Panel_Over:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Panel_Item:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Text_Over:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010900168))
  else
    self.WidgetBP.Panel_Over:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Panel_Item:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.RichText_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TitleName))
    self.ItemDataList = ItemDataList
    self.WidgetBP.UniFallView_Item:BP_ResetItems(#ItemDataList)
  end
end

function c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2:UniFallView_Item_BP_OnEntryInitialized(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local MaterialData = self.ItemDataList[LuaIndex]
  if not MaterialData then
    _SP.Logger.LogWarn("c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2:UniFallView_RewardList_BP_OnEntryInitialized MaterialData is nil")
    return
  end
  self:UnRegisterBtnBindEvent(LuaIndex)
  if not self.BindItemBtnIDList[LuaIndex] then
    self.BindItemBtnIDList[LuaIndex] = {}
  end
  local MaterialNum = MaterialData.Count or 0
  local MaterialID = MaterialData.ItemID or 0
  self.BindItemBtnIDList[LuaIndex].ShowItem = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, MaterialID, MaterialNum, nil, true, nil)
  Widget.Frame_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.BindItemBtnIDList[LuaIndex].Click = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickedMaterialItem, LuaIndex)
end

function c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2:UniFallView_Item_BP_OnEntryReleased(DelegateID, Index, Widget)
  self:UnRegisterBtnBindEvent(Index + 1)
end

function c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2:UnRegisterBtnBindEvent(LuaIndex)
  if self.BindItemBtnIDList[LuaIndex] then
    if self.BindItemBtnIDList[LuaIndex].Click then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindItemBtnIDList[LuaIndex].Click)
    end
    if self.BindItemBtnIDList[LuaIndex].ShowItem then
      _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.BindItemBtnIDList[LuaIndex].ShowItem)
    end
  end
  self.BindItemBtnIDList[LuaIndex] = nil
end

function c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2:UnRegisterAllBtnBindEvent()
  for _, v in pairs(self.BindItemBtnIDList or {}) do
    if v then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.Click)
      _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(v.ShowItem)
    end
  end
  self.BindItemBtnIDList = {}
end

function c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2:OnClickedMaterialItem(DelegateID, LuaIndex)
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule then
    local ItemListIdsV = {}
    for _, ItemData in pairs(self.ItemDataList) do
      table.insert(ItemListIdsV, ItemData.ItemID)
    end
    local args = {ItemListIds = ItemListIdsV, CurClickIndex = LuaIndex}
    PopupModule:OnShowPropsTips(args)
  end
end

return c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2
