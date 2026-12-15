local c_UMG_SkinMysteryBox_Probability = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local TABLE_HEADER_TEXT_ID = {
  DrawCount = 1040500080,
  CoinName = 1040500081,
  RewardName = 1040500084,
  RewardNum = 1040500085,
  Weight1To5 = 1040500086,
  Weight6To10 = 1040500087,
  Other = 1040500088
}
local PROBABILITY_COLUMN_COUNT = 6

function c_UMG_SkinMysteryBox_Probability:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Content_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Content_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", 1040500077)
  self:SetWidgetLuaBindingLocalizedText("Text_Content_Text", 1040500078)
  self:SetWidgetLuaBindingLocalizedText("Text_Title_1_Text", 1040500079)
  self:SetWidgetLuaBindingLocalizedText("Text_Title_2_Text", 1040500082)
  self:SetWidgetLuaBindingLocalizedText("Text_Content_1_Text", 1040500083)
  self:SetWidgetLuaBindingLocalizedText("Text_Content_2_Text", 1040500089)
  self.MysteryBoxUISystem = self.ParentSubModule:GetActivitySkinMysteryBoxUISystem()
  if not self.MysteryBoxUISystem then
    _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Probability:OnInitialize() MysteryBoxUISystem is nil")
    return
  end
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  self.CostListController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Probability_List)
  self.WeightListController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Probability_List_1)
  self.ProbabilityListController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Probability_List_2)
  if not (self.CostListController and self.WeightListController) or not self.ProbabilityListController then
    _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Probability:OnInitialize() list controller is nil")
  end
  self.CostTableData = nil
  self.WeightTableData = nil
  self.ProbabilityTableData = nil
end

function c_UMG_SkinMysteryBox_Probability:OnUnInitialize()
end

function c_UMG_SkinMysteryBox_Probability:OnShow()
end

function c_UMG_SkinMysteryBox_Probability:OnHidden()
end

function c_UMG_SkinMysteryBox_Probability:UpdateProbabilityInfo()
  self.ProbabilityItems = self:GetProbabilityItems()
  self:BuildCostTableData()
  self:BuildWeightTableData()
  self:BuildProbabilityTableData()
  if self.CostListController then
    self.CostListController:SetTableData(self.CostTableData)
  end
  if self.WeightListController then
    self.WeightListController:SetTableData(self.WeightTableData)
  end
  if self.ProbabilityListController then
    self.ProbabilityListController:SetTableData(self.ProbabilityTableData)
  end
end

function c_UMG_SkinMysteryBox_Probability:BuildCostTableData()
  local SkinBlindBoxModule = self:GetOtherSubModule("SkinBlindBox")
  local ActivityID = self.MysteryBoxUISystem:GetActivityID()
  local CoinCosts = SkinBlindBoxModule and SkinBlindBoxModule:GetCoinCosts(ActivityID) or {}
  local Rows = {}
  for Index = 1, #CoinCosts do
    Rows[#Rows + 1] = {
      {
        Text = tostring(Index)
      },
      {
        Text = tostring(CoinCosts[Index] or 0)
      }
    }
  end
  self.CostTableData = {
    Header = {
      {
        TextID = TABLE_HEADER_TEXT_ID.DrawCount
      },
      {
        TextID = TABLE_HEADER_TEXT_ID.CoinName
      }
    },
    Rows = Rows
  }
end

function c_UMG_SkinMysteryBox_Probability:BuildWeightTableData()
  local Rows = {}
  for _, Item in ipairs(self.ProbabilityItems) do
    local WeightRow = self:GetWeightTableRow(Item.BlindBoxDropID)
    Rows[#Rows + 1] = {
      self:BuildItemNameCell(Item),
      {
        Text = tostring(WeightRow and tonumber(WeightRow.IemNum) or 0)
      },
      {
        Text = tostring(WeightRow and tonumber(WeightRow.WeightParam1) or 0)
      },
      {
        Text = tostring(WeightRow and tonumber(WeightRow.WeightParam2) or 0)
      }
    }
  end
  self.WeightTableData = {
    Header = {
      {
        TextID = TABLE_HEADER_TEXT_ID.RewardName
      },
      {
        TextID = TABLE_HEADER_TEXT_ID.RewardNum
      },
      {
        TextID = TABLE_HEADER_TEXT_ID.Weight1To5
      },
      {
        TextID = TABLE_HEADER_TEXT_ID.Weight6To10
      }
    },
    Rows = Rows
  }
end

function c_UMG_SkinMysteryBox_Probability:BuildItemNameCell(Item)
  local NameID = self:GetItemNameID(Item.ItemID)
  local ItemCount = Item.ItemCount or 0
  if ItemCount <= 1 then
    return {TextID = NameID}
  end
  return {
    Text = _SP.MultiLanguageManager:GetLanguageTransData(NameID) .. "*" .. ItemCount
  }
end

function c_UMG_SkinMysteryBox_Probability:BuildProbabilityTableData()
  local Items = self.ProbabilityItems
  local DisplayColumnCount = math.min(#Items, PROBABILITY_COLUMN_COUNT)
  local Header = {
    {
      TextID = TABLE_HEADER_TEXT_ID.DrawCount
    }
  }
  for Col = 1, DisplayColumnCount do
    local Item = Items[Col]
    local bUseOther = Col == PROBABILITY_COLUMN_COUNT or #Items < PROBABILITY_COLUMN_COUNT and Col == #Items
    if bUseOther then
      Header[#Header + 1] = {
        TextID = TABLE_HEADER_TEXT_ID.Other
      }
    else
      Header[#Header + 1] = self:BuildItemNameCell(Item)
    end
  end
  local ItemWeightLists = {}
  for Col = 1, DisplayColumnCount do
    local Item = Items[Col]
    if Item then
      local ProbabilityRow = self:GetProbabilityTableRow(Item.BlindBoxDropID)
      ItemWeightLists[Col] = ProbabilityRow and ProbabilityRow.WeightList or {}
    else
      ItemWeightLists[Col] = {}
    end
  end
  local RowCount = #ItemWeightLists[1]
  local Rows = {}
  for Index = 1, RowCount do
    local Row = {
      {
        Text = tostring(Index)
      }
    }
    for Col = 1, DisplayColumnCount do
      Row[#Row + 1] = {
        Text = tostring(ItemWeightLists[Col][Index] or 0)
      }
    end
    Rows[#Rows + 1] = Row
  end
  self.ProbabilityTableData = {Header = Header, Rows = Rows}
end

function c_UMG_SkinMysteryBox_Probability:GetProbabilityItems()
  local Items = {}
  local GrandPrize = self.MysteryBoxUISystem:GetGrandPrizeInfo()
  if GrandPrize then
    local FirstReward = self.MysteryBoxUISystem:GetFirstReward()
    local GrandPrizeItemID = FirstReward and FirstReward.ItemID or GrandPrize.ItemID
    local GrandPrizeItemCount = FirstReward and FirstReward.ItemCount or GrandPrize.ItemCount
    Items[#Items + 1] = {
      BlindBoxDropID = GrandPrize.BlindBoxDropID,
      ItemID = GrandPrizeItemID,
      ItemCount = GrandPrizeItemCount
    }
  end
  for _, Reward in ipairs(self.MysteryBoxUISystem:GetRewardPool()) do
    Items[#Items + 1] = {
      BlindBoxDropID = Reward.BlindBoxDropID,
      ItemID = Reward.ItemID,
      ItemCount = Reward.ItemCount
    }
  end
  return Items
end

function c_UMG_SkinMysteryBox_Probability:GetItemNameID(ItemID)
  local ItemInfo = self.ItemTableReader and self.ItemTableReader:GetItemInfoById(ItemID)
  return ItemInfo and tonumber(ItemInfo.Name) or 0
end

function c_UMG_SkinMysteryBox_Probability:GetWeightTableRow(BlindBoxDropID)
  local TableType = _SP.DataManager.DBConfig.TableType.C_BlindBoxWeightTable
  if not TableType or not BlindBoxDropID then
    return nil
  end
  return _SP.DataManager:GetTableRowByID(TableType, BlindBoxDropID)
end

function c_UMG_SkinMysteryBox_Probability:GetProbabilityTableRow(BlindBoxDropID)
  local TableType = _SP.DataManager.DBConfig.TableType.C_BlindBoxProbabilityTable
  if not TableType or not BlindBoxDropID then
    return nil
  end
  return _SP.DataManager:GetTableRowByID(TableType, BlindBoxDropID)
end

return c_UMG_SkinMysteryBox_Probability
