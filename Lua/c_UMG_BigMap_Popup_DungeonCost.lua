local c_UMG_BigMap_Popup_DungeonCost = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Comp_Base")

function c_UMG_BigMap_Popup_DungeonCost:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_CostWord_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Cost_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Txt_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Cost_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:SetWidgetLuaBindingLocalizedText("Txt_CostWord_Text", 1010500003)
end

function c_UMG_BigMap_Popup_DungeonCost:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_BigMap_Popup_DungeonCost:OnLoadData(TagInfo, WaitingList)
  if not TagInfo or not TagInfo.TagID then
    return
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  if ItemTableReader and ItemTableReader.GetItemInfoById then
    local itemData = ItemTableReader:GetItemInfoById(_SP.DataManager.DataEnumTypeConfig.PlayerDataType.Stamina)
    if itemData and itemData.Icon and self.IconLoader then
      self.IconLoader:LoadIcon(itemData.Icon, self, self.OnLoadCostImg, nil, nil, "BigMapDungeon")
    end
  end
  local DungeonTypeID = 0
  local VitalityCost = 0
  local C_WorldDungeonNPCTabInfo
  local P_FunctionalNPCTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable, TagInfo.TagID)
  if P_FunctionalNPCTableInfo and P_FunctionalNPCTableInfo.TemplateID then
    C_WorldDungeonNPCTabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WorldDungeonNPCTable, P_FunctionalNPCTableInfo.TemplateID)
  end
  if C_WorldDungeonNPCTabInfo then
    local P_RepeatableDungeonsTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable)
    local DungeonID = C_WorldDungeonNPCTabInfo.DungeonID or 0
    if 0 == DungeonID and C_WorldDungeonNPCTabInfo.DungeonGroupID and C_WorldDungeonNPCTabInfo.DungeonGroupID > 0 then
      for _, info in pairs(P_RepeatableDungeonsTable) do
        if C_WorldDungeonNPCTabInfo.DungeonGroupID == info.DungeonGroupID then
          DungeonTypeID = info.DungeonTypeID or 0
          break
        end
      end
    else
      local P_RepeatableDungeonsTableInfo = P_RepeatableDungeonsTable[DungeonID]
      if P_RepeatableDungeonsTableInfo then
        DungeonTypeID = P_RepeatableDungeonsTableInfo.DungeonTypeID or 0
      end
    end
    if 0 ~= DungeonTypeID then
      local P_DungeonsTypeTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DungeonsTypeTable, DungeonTypeID)
      if P_DungeonsTypeTableInfo and P_DungeonsTypeTableInfo.VitalityCost then
        VitalityCost = P_DungeonsTypeTableInfo.VitalityCost or 0
      end
    end
  end
  self:SetWidgetLuaBindingValue("Txt_Cost_Text", tostring(VitalityCost))
  if not self.WidgetBP or not self.WidgetBP.CostTextColor then
    return
  end
  if VitalityCost <= _SP.NetWork:GetStaminaCur() then
    if self.WidgetBP.CostTextColor[1] then
      self:SetWidgetLuaBindingValue("Txt_Cost_ColorAndOpacity", self.WidgetBP.CostTextColor[1])
    end
  elseif self.WidgetBP.CostTextColor[2] then
    self:SetWidgetLuaBindingValue("Txt_Cost_ColorAndOpacity", self.WidgetBP.CostTextColor[2])
  end
end

function c_UMG_BigMap_Popup_DungeonCost:OnLoadCostImg(IconObject)
  if IconObject then
    self:SetWidgetLuaBindingValue("Img_Cost_SetBrushFromTexture", IconObject)
  end
end

return c_UMG_BigMap_Popup_DungeonCost
