local c_UMG_HuntDetailsUI_MonsterDetails_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HuntDetailsUI_MonsterDetails_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ItemInfo_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.HuntDetailsUISys = self:GetSubModuleSystem("HuntNodeMonsterDetailUI")
  self.BindItemListClick = {}
  self.UniFallViewItemEntryHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryInitialized, self, self.OnItemEntryInitialized)
  self.UniFallViewItemReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryReleased, self, self.OnItemEntryReleased)
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup:ClearData()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewItemEntryHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewItemReleaseHandle)
  for _, v in pairs(self.BindItemListClick) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.WidgetBP.UniFallView_Item:ClearItems()
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup:OnItemEntryInitialized(DelegateID, Index, Widget, EntryControllerID)
  local LuaIndex = Index + 1
  local MonsterList = self.HuntDetailsUISys:GetMonsterList()
  if not MonsterList or 0 == #MonsterList then
    return
  end
  local MonsterInfo = MonsterList[LuaIndex]
  local MonsterTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MonsterInfoTable, MonsterInfo.ID)
  local ItemController = self.ViewModel:GetWidgetLuaObjectByUserWidget(Widget)
  if ItemController then
    ItemController:SetIconPath(MonsterInfo.IconPath)
    ItemController:SetItemCountText(tostring(0))
  end
  if 1 == LuaIndex then
    local MonsterInfo = MonsterList[LuaIndex]
    self:SetWidgetLuaBindingLocalizedText("Text_Name_Text", MonsterInfo.Name)
    if MonsterTableInfo then
      self:SetWidgetLuaBindingLocalizedText("ItemInfo_Text_Description_Text", MonsterTableInfo.Desc)
    end
    self.WidgetBP.UniFallView_Item:BP_SetSelectedItem(Index)
  end
  self.BindItemListClick[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickItem, LuaIndex)
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup:OnClickItem(delegateID, IndexN)
  local ItemNum = self.WidgetBP.UniFallView_Item:GetListItems()
  if not IndexN or IndexN <= 0 or IndexN > ItemNum then
    return
  end
  self.WidgetBP.UniFallView_Item:BP_SetSelectedItem(IndexN - 1)
  local MonsterList = self.HuntDetailsUISys:GetMonsterList()
  local MonsterInfo = MonsterList[IndexN]
  self:SetWidgetLuaBindingLocalizedText("Text_Name_Text", MonsterInfo.Name)
  local MonsterTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MonsterInfoTable, MonsterInfo.ID)
  if MonsterTableInfo then
    self:SetWidgetLuaBindingLocalizedText("ItemInfo_Text_Description_Text", MonsterTableInfo.Desc)
  end
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup:OnItemEntryReleased(DelegateID, Index)
  local LuaIndex = Index + 1
  local BindHandle = self.BindItemListClick[LuaIndex]
  if BindHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(BindHandle)
    self.BindItemListClick[LuaIndex] = nil
  end
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup:OnUnInitialize()
  self:ClearData()
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup:OnShow()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1010100026)
  local MonsterList = self.HuntDetailsUISys:GetMonsterList()
  self.WidgetBP.UniFallView_Item:BP_SetListItems(#MonsterList)
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup:OnHidden()
  self:ClearData()
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.HuntDetailsUISys:TryExitSystem()
end

return c_UMG_HuntDetailsUI_MonsterDetails_Popup
