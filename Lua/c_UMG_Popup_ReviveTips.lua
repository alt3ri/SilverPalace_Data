local AScenarioPlayer = require("Module.CommonSubModule.SubModule_Scenario.ModuleSystem.ScenarioPlayer.AScenarioPlayer")
local c_UMG_Popup_ReviveTips = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Popup_ReviveTips:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemInfo_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.reviveSystem = self.ParentSubModule:GetSubModuleSystem("RevivePopupSystem")
  self.reviveItemList = {}
  self.characterID = nil
  self.bindClick = {}
  self.bindHover = {}
  self.isTick = false
  self.ShowItemBPDelegateList = {}
end

function c_UMG_Popup_ReviveTips:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Popup_ReviveTips:OnHidden()
  self.reviveSystem:OnSetIsTickTime(false)
  self.isTick = false
  self.len = 0
  self:OnUnBind()
end

function c_UMG_Popup_ReviveTips:OnUnBind()
  if self.bindInit then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindInit)
    self.bindInit = nil
  end
  if self.PlayerDetailDataModule and self.ItemChangeDele then
    self.PlayerDetailDataModule:UnRegisterOnBagItemChanged(self.ItemChangeDele)
    self.ItemChangeDele = nil
  end
  if self.bindClick and _SP.SPUtil.CountTableNum(self.bindClick) > 0 then
    for k, v in pairs(self.bindClick) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    self.bindClick = {}
  end
  if self.bindHover and _SP.SPUtil.CountTableNum(self.bindHover) > 0 then
    for k, v in pairs(self.bindHover) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    self.bindHover = {}
  end
  if self.ShowItemBPDelegateList and _SP.SPUtil.CountTableNum(self.ShowItemBPDelegateList) > 0 then
    for k, v in pairs(self.ShowItemBPDelegateList) do
      _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(v)
    end
    self.ShowItemBPDelegateList = {}
  end
  if self.reviveSystem and self.needTickDele then
    self.reviveSystem:UnRegisterItemCDChanged(self.needTickDele)
  end
  if self.bindAttrData then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindAttrData)
    self.bindAttrData = nil
  end
end

function c_UMG_Popup_ReviveTips:OnSetCharacterID(Params)
  if Params then
    if type(Params) == "table" then
      self.SwitcherHandle = Params.SwitcherHandle
      self.characterID = Params.ActiveParams.PopupReviveTips
    elseif type(Params) == "number" then
      self.characterID = Params
    else
      _SP.Logger.LogError("c_UMG_Popup_ReviveTips:OnSetCharacterID() Params is not valid")
    end
  end
end

function c_UMG_Popup_ReviveTips:OnShow()
  if self.reviveSystem then
    self.needTickDele = self.reviveSystem:RegisterItemCDChanged(self, self.OnNeedTick)
  end
  self.len = 0
  self:OnRefreshList()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text", 1010700006)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", 1010700007)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1010700184)
  local characterName = self.PlayerDetailDataModule:GetCharacterName(self.characterID)
  self:SetWidgetLuaBindingLocalizedText("Text_Tips_Text", 1010700125, nil, characterName)
  self.WidgetBP.ItemInfo.Img_Line:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1.Key_Console:WBPSetText((_SP.MultiLanguageManager:GetLanguageTransData(1000001050)))
  self.WidgetBP.UMG_Popup_Bottom_Button.Btn_2.Key_Console:WBPSetText((_SP.MultiLanguageManager:GetLanguageTransData(1000001051)))
end

function c_UMG_Popup_ReviveTips:OnRefreshList()
  if not self.WidgetBP.UniFallView_Item then
    return
  end
  self.WidgetBP.UniFallView_Item:ClearItems()
  if not self.PlayerDetailDataModule then
    return
  end
  self.reviveItemList = {}
  self.selectIndex = 1
  local reviveItemList = self.PlayerDetailDataModule:GetReviveItemList()
  if not reviveItemList or _SP.SPUtil.CountTableNum(reviveItemList) <= 0 then
    return
  end
  for _, v in pairs(reviveItemList) do
    local itemData = v
    if itemData then
      self.reviveItemList[#self.reviveItemList + 1] = itemData
    end
  end
  self:OnSeleItem()
  self:OnRefreshItemList()
  self:OnNeedTick()
end

function c_UMG_Popup_ReviveTips:OnNeedTick(nowTime)
  local curTime = 0
  if not nowTime then
    curTime = self.reviveSystem:OnGetCurTime()
  else
    curTime = nowTime
  end
  if not self.isTick then
    local isNeedTick = false
    for _, v in pairs(self.reviveItemList) do
      local itemData = v
      if itemData and itemData.CDData and itemData.CDData.CDTime and curTime < itemData.CDData.CDTime then
        isNeedTick = true
        break
      end
    end
    self.reviveSystem:OnSetIsTickTime(isNeedTick)
    self.isTick = true
  end
  self:OnRefreshCDs(curTime)
end

function c_UMG_Popup_ReviveTips:OnRefreshItemList()
  if self.bindInit then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindInit)
    self.bindInit = nil
  end
  self.bindInit = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Item.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.WidgetBP.UniFallView_Item:BP_SetListItems(#self.reviveItemList)
  if self.bindAttrData then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindAttrData)
    self.bindAttrData = nil
  end
end

function c_UMG_Popup_ReviveTips:OnEntryInitialized(DeleID, i, Widget)
  local LuaIndex = i + 1
  local itemData = self.reviveItemList[LuaIndex]
  if not Widget or not itemData then
    return
  end
  _SP.UIManager:SetNavigationContextId(Widget.Item, 8, false)
  if self.bindClick[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindClick[LuaIndex])
    self.bindClick[LuaIndex] = nil
  end
  if self.bindHover[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindHover[LuaIndex])
    self.bindHover[LuaIndex] = nil
  end
  self.bindClick[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Item.Btn_ClickArea.OnClicked, self, self.OnClickItem, LuaIndex, Widget)
  self.bindHover[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Item.Btn_ClickArea.OnHovered, self, self.OnHoverItem, LuaIndex, Widget)
  if LuaIndex == self.selectIndex then
    Widget.Item.Frame_Select:SetRenderOpacity(1)
    Widget.Item:WBPSetSelect(true)
  else
    Widget.Item:WBPSetSelect(false)
  end
  local nowTime = self.reviveSystem:OnGetCurTime()
  if Widget.Panel_Mask and Widget.Text_Mask_Cooling and Widget.Img_Mask then
    if not (itemData and itemData.CDData and itemData.CDData.CDTime) or itemData.CDData.CDTime <= 0 then
      Widget.Panel_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      local time = itemData.CDData.CDTime - nowTime
      if time <= 0 then
        Widget.Panel_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
      else
        local CD = self:GetOtherSubModule("ItemTableReader"):GetItemCDTime(itemData.ItemID)
        if 0 ~= CD then
          local percent = time / CD
          local imageMaterial = Widget.Img_Mask:GetDynamicMaterial()
          if imageMaterial then
            imageMaterial:SetScalarParameterValue("Percent", percent)
            imageMaterial:SetScalarParameterValue("Width", 1)
          end
          Widget.Img_Mask:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        else
          Widget.Img_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
        Widget.Panel_Mask:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        Widget.Text_Mask_Cooling:SetText(time)
      end
    end
  end
  if self.ShowItemBPDelegateList[LuaIndex] then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.ShowItemBPDelegateList[LuaIndex])
  end
  local ItemNum = itemData.item_num or 0
  self.ShowItemBPDelegateList[LuaIndex] = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget.Item, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, itemData.ItemID, ItemNum, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
end

function c_UMG_Popup_ReviveTips:OnRefreshCDs(nowTime)
  local NeedTick = false
  for i = 1, #self.reviveItemList do
    local itemData = self.reviveItemList[i]
    local Widget = self.WidgetBP.UniFallView_Item:GetEntryWidgetFromItem(i - 1)
    if not Widget or not itemData then
      return
    end
    if Widget.Panel_Mask and Widget.Text_Mask_Cooling and Widget.Img_Mask then
      if not (itemData and itemData.CDData.CDTime) or itemData.CDData.CDTime <= 0 then
        Widget.Panel_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
      else
        local time = itemData.CDData.CDTime - nowTime
        if time <= 0 then
          Widget.Panel_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
        else
          local CD = self:GetOtherSubModule("ItemTableReader"):GetItemCDTime(itemData.ItemID)
          if 0 ~= CD then
            local percent = time / CD
            local imageMaterial = Widget.Img_Mask:GetDynamicMaterial()
            if imageMaterial then
              imageMaterial:SetScalarParameterValue("Percent", percent)
              imageMaterial:SetScalarParameterValue("Width", 1)
            end
            Widget.Img_Mask:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          else
            Widget.Img_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
          end
          Widget.Panel_Mask:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          Widget.Text_Mask_Cooling:SetText(time)
          NeedTick = true
        end
      end
    end
  end
  self.isTick = NeedTick
end

function c_UMG_Popup_ReviveTips:OnClickItem(DeleID, index, Widget)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    self:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  else
    if self.selectIndex == index then
      return
    end
    self.selectIndex = index
    self:OnSeleItem()
  end
end

function c_UMG_Popup_ReviveTips:OnHoverItem(DeleID, index, Widget)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    if self.selectIndex == index then
      return
    end
    self.selectIndex = index
    self:OnSeleItem()
  end
end

function c_UMG_Popup_ReviveTips:OnSeleItem()
  local itemData = self.reviveItemList[self.selectIndex]
  for i = 1, #self.reviveItemList do
    local Widget = self.WidgetBP.UniFallView_Item:GetEntryWidgetFromItem(i - 1)
    if Widget then
      Widget.Item:WBPSetSelect(false)
    end
  end
  local Widget = self.WidgetBP.UniFallView_Item:GetEntryWidgetFromItem(self.selectIndex - 1)
  if Widget then
    Widget.Item.Frame_Select:SetRenderOpacity(1)
    Widget.Item:WBPSetSelect(true)
  end
  local itemName = itemData.Name
  self:SetWidgetLuaBindingLocalizedText("Text_Name_Text", itemName)
  self.DescList = {}
  local OutsideBuffModule = self:GetOtherSubModule("OutsideBuff")
  local BuffList = itemData.AttrData and itemData.AttrData.BuffList
  if OutsideBuffModule and BuffList then
    for index, buff_id in ipairs(BuffList) do
      self.DescList[index] = OutsideBuffModule:GetBuffDescText(buff_id) or ""
    end
  end
  self.IconList = {}
  local iconPathList = self:GetOtherSubModule("ItemTableReader"):GetShowEffectIconByID(itemData.ItemID)
  if iconPathList then
    _SP.CopyTable(iconPathList, self.IconList)
  else
    self.IconList = {}
  end
  local itemDesc = itemData.Desc
  local itemDescParams = itemData.DescParams
  if type(itemDescParams) == "string" and "" ~= itemDescParams then
    itemDescParams = _SP.SPUtil.split(itemDescParams, "#", true)
  end
  if type(itemDescParams) == "table" and #itemDescParams > 0 then
    self:SetWidgetLuaBindingLocalizedText("ItemInfo_Text_Description_Text", itemDesc, nil, table.unpack(itemDescParams))
  else
    self:SetWidgetLuaBindingLocalizedText("ItemInfo_Text_Description_Text", itemDesc)
  end
end

function c_UMG_Popup_ReviveTips:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  self:OnCloseWidget()
end

function c_UMG_Popup_ReviveTips:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:OnCloseWidget()
end

function c_UMG_Popup_ReviveTips:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  local itemData = {}
  _SP.CopyTable(self.reviveItemList[self.selectIndex], itemData)
  itemData.item_num = 1
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_Popup_ReviveTips :BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent Popup is nil")
    return
  end
  if not itemData.CDData.CDTime or itemData.CDData.CDTime <= 0 then
    self.PlayerDetailDataModule:UseItemWithCharacterID(itemData, self.characterID)
  else
    local CDTime = itemData.CDData.CDTime
    local curTime = self.reviveSystem:OnGetCurTime()
    local time = CDTime - curTime
    if time <= 0 then
      self.PlayerDetailDataModule:UseItemWithCharacterID(itemData, self.characterID)
    else
      local itemName = itemData.Name
      Popup:ShowToastWidgetByID(1010700127, _SP.LocalizeUtil.LocalizeMark(0), itemName, time)
      return
    end
  end
  Popup:ShowToastWidgetByID(1010700126, nil, self.PlayerDetailDataModule:GetCharacterName(self.characterID))
  self:OnCloseWidget()
end

function c_UMG_Popup_ReviveTips:OnCloseWidget()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  else
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

return c_UMG_Popup_ReviveTips
