local SM_BW_SelectGiftUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_SelectGiftUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_SelectGiftUI/SMC_BW_SelectGiftUI"):New()
SM_BW_SelectGiftUI.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_SelectGiftUI/SL_BW_SelectGiftUI"):New()

function SM_BW_SelectGiftUI:OnInitialize(MainModuleConfig)
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  if not self.ItemTableReader then
    _SP.Logger.LogWarn("SM_BW_SelectGiftUI:OnInitialize ItemTableReader is nil")
  end
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("SM_BW_SelectGiftUI:OnInitialize PlayerDetailDataModule is nil")
  end
end

function SM_BW_SelectGiftUI:OnUnInitialize()
end

function SM_BW_SelectGiftUI:ConfirmUseSelectAwardItem(ItemID, Count, SelectedItemIDList)
  if not self or type(self.GetOtherSubModule) ~= "function" then
    _SP.Logger.LogWarn("SM_BW_SelectGiftUI:ConfirmUseSelectAwardItem invalid self")
    return false
  end
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("SM_BW_SelectGiftUI:PlayerDetailDataModule is nil")
    return false
  end
  return self.PlayerDetailDataModule:UseSelectAwardItem(ItemID, Count, SelectedItemIDList)
end

function SM_BW_SelectGiftUI:BuildSelectAwardUseParam(GiftItemID, Title, TipText, ConfirmEnable)
  local ItemTableType = _SP.DataManager.DBConfig.TableType.P_ItemTable
  local GiftItemConfig = _SP.DataManager:GetTableRowByID(ItemTableType, GiftItemID)
  if not GiftItemConfig then
    _SP.Logger.LogWarn("SM_BW_SelectGiftUI:BuildSelectAwardUseParam gift item config not found, ItemID=%s", tostring(GiftItemID))
    return
  end
  if GiftItemConfig.UseType ~= _SP.DataManager.DataEnumTypeConfig.UseEffectType.SelectAward then
    _SP.Logger.LogWarn("SM_BW_SelectGiftUI:BuildSelectAwardUseParam gift item is not SelectAward, ItemID=%s", tostring(GiftItemID))
    return
  end
  local Param = GiftItemConfig.Param
  if type(Param) ~= "table" then
    _SP.Logger.LogWarn("SM_BW_SelectGiftUI:BuildSelectAwardUseParam Param must be a table, ItemID=%s, ParamType=%s", tostring(GiftItemID), type(Param))
    return
  end
  local SegmentCount = #Param
  if SegmentCount < 3 or 0 ~= (SegmentCount - 1) % 2 then
    _SP.Logger.LogWarn("SM_BW_SelectGiftUI:BuildSelectAwardUseParam Param must contain SelectCount and ID/count pairs, ItemID=%s, SegmentCount=%s", tostring(GiftItemID), tostring(SegmentCount))
    return
  end
  local SelectCount = Param[1]
  if type(SelectCount) ~= "number" or SelectCount <= 0 or 0 ~= SelectCount % 1 then
    _SP.Logger.LogWarn("SM_BW_SelectGiftUI:BuildSelectAwardUseParam invalid SelectCount, ItemID=%s, Value=%s", tostring(GiftItemID), tostring(SelectCount))
    return
  end
  local ItemList = {}
  for Index = 2, SegmentCount, 2 do
    local CandidateID = Param[Index]
    local CandidateCount = Param[Index + 1]
    if type(CandidateID) ~= "number" or CandidateID <= 0 or 0 ~= CandidateID % 1 then
      _SP.Logger.LogWarn("SM_BW_SelectGiftUI:BuildSelectAwardUseParam invalid candidate ID, ItemID=%s, PairIndex=%s, Value=%s", tostring(GiftItemID), tostring(Index / 2), tostring(CandidateID))
      return
    end
    if type(CandidateCount) ~= "number" or CandidateCount <= 0 or 0 ~= CandidateCount % 1 then
      _SP.Logger.LogWarn("SM_BW_SelectGiftUI:BuildSelectAwardUseParam invalid candidate count, ItemID=%s, PairIndex=%s, Value=%s", tostring(GiftItemID), tostring(Index / 2), tostring(CandidateCount))
      return
    end
    local RealItemID
    local GiftChildItemConfig = _SP.DataManager:GetTableRowByID(ItemTableType, CandidateID)
    if GiftChildItemConfig then
      if GiftChildItemConfig.UseType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.AddCharacter then
        RealItemID = GiftChildItemConfig.Param[1]
      elseif GiftChildItemConfig.UseType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.AddMotive then
        RealItemID = GiftChildItemConfig.Param[1]
      end
    else
      _SP.Logger.LogWarn("SM_BW_SelectGiftUI:BuildSelectAwardUseParam GiftChildItemConfig Is Nil ItemID: " .. GiftItemID)
    end
    ItemList[#ItemList + 1] = {
      ClaimItemID = CandidateID,
      ItemID = RealItemID,
      ItemCount = CandidateCount
    }
  end
  local ItemType = self:GetSelectGiftChildItemType(GiftItemID)
  local Param = {}
  local ActiveReason = "CommonItem"
  if ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
    ActiveReason = "CharacterCard"
    Param = {
      GiftItemID = GiftItemID,
      Type = ItemType,
      ItemList = ItemList,
      Title = Title,
      TipText = TipText,
      ConfirmEnable = ConfirmEnable,
      ConfirmCallBack = function(SelectedItemID)
        return self:ConfirmUseSelectAwardItem(Param.GiftItemID, 1, {SelectedItemID})
      end
    }
  elseif ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Motive then
    ActiveReason = "Motive"
    Param = {
      GiftItemID = GiftItemID,
      Type = ItemType,
      ItemList = ItemList,
      Title = Title,
      TipText = TipText,
      ConfirmEnable = ConfirmEnable,
      ConfirmCallBack = function(SelectedItemID)
        return self:ConfirmUseSelectAwardItem(Param.GiftItemID, 1, {SelectedItemID})
      end
    }
  else
    Param = {
      GiftItemID = GiftItemID,
      SelectCount = SelectCount,
      ItemList = ItemList,
      Title = Title
    }
  end
  _SP.SystemFunctionController:SwitchGroupByUserOperation("SelectGiftUI", Param, ActiveReason)
end

function SM_BW_SelectGiftUI:BuildCharacterSelectionItemList(ItemIDList)
  if type(ItemIDList) ~= "table" or #ItemIDList <= 0 or not self.ItemTableReader then
    _SP.Logger.LogWarn("SM_BW_SelectGiftUI:BuildCharacterSelectionItemList invalid ItemIDList or ItemTableReader")
    return nil
  end
  local ItemList = {}
  local ItemTableType = _SP.DataManager.DBConfig.TableType.P_ItemTable
  local CharacterCardType = _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard
  local AddCharacterType = _SP.DataManager.DataEnumTypeConfig.UseEffectType.AddCharacter
  for _, ClaimItemID in ipairs(ItemIDList) do
    if type(ClaimItemID) ~= "number" or ClaimItemID <= 0 or 0 ~= ClaimItemID % 1 then
      _SP.Logger.LogWarn("SM_BW_SelectGiftUI:BuildCharacterSelectionItemList invalid ItemID:%s", tostring(ClaimItemID))
      return nil
    end
    local ItemConfig = _SP.DataManager:GetTableRowByID(ItemTableType, ClaimItemID)
    local CharacterID = ItemConfig and ItemConfig.Param and tonumber(ItemConfig.Param[1]) or 0
    if not ItemConfig or self.ItemTableReader:GetItemTypeByID(ClaimItemID) ~= CharacterCardType or ItemConfig.UseType ~= AddCharacterType or CharacterID <= 0 or 0 ~= CharacterID % 1 then
      _SP.Logger.LogWarn("SM_BW_SelectGiftUI:BuildCharacterSelectionItemList candidate is not a valid character card, ItemID:%s", tostring(ClaimItemID))
      return nil
    end
    ItemList[#ItemList + 1] = {
      ClaimItemID = ClaimItemID,
      ItemID = CharacterID,
      ItemCount = 1
    }
  end
  return ItemList
end

function SM_BW_SelectGiftUI:OpenItemSelection(Params)
  if type(Params) ~= "table" or type(Params.Title) ~= "number" and type(Params.Title) ~= "string" or "number" ~= type(Params.TipText) and "string" ~= type(Params.TipText) or Params.ConfirmEnable ~= nil and type(Params.ConfirmEnable) ~= "boolean" or "table" ~= type(Params.ConfirmCallbackTarget) or type(Params.ConfirmCallback) ~= "function" then
    _SP.Logger.LogWarn("SM_BW_SelectGiftUI:OpenItemSelection invalid Params")
    return false
  end
  local ItemList = self:BuildCharacterSelectionItemList(Params.ItemIDList)
  if not ItemList then
    return false
  end
  local SelectGiftParam = {
    ExternalSelection = true,
    Type = _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard,
    ItemList = ItemList,
    Title = Params.Title,
    SecondTitle = Params.SecondTitle,
    TipText = Params.TipText,
    ConfirmBtnText = Params.ConfirmBtnText,
    ConfirmEnable = Params.ConfirmEnable ~= false,
    ConfirmCallbackTarget = Params.ConfirmCallbackTarget,
    ConfirmCallback = Params.ConfirmCallback,
    ConfirmCallbackContext = Params.ConfirmCallbackContext,
    IsGachaSelfSeletct = Params.IsGachaSelfSeletct,
    TitleIcon = Params.TitleIcon
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("SelectGiftUI", SelectGiftParam, "CharacterCard")
  return true
end

function SM_BW_SelectGiftUI:TryExitSelectGiftUI()
  local SelectGiftSystem = self:GetSubModuleSystem("SelectGift")
  if not SelectGiftSystem then
    _SP.Logger.LogWarn("SM_BW_SelectGiftUI:TryExitSelectGiftUI SelectGiftSystem is nil")
    return false
  end
  SelectGiftSystem:TryExitSystem()
  return true
end

function SM_BW_SelectGiftUI:GetSelectGiftChildItemType(ItemID)
  local ItemTableType = _SP.DataManager.DBConfig.TableType.P_ItemTable
  local GiftItemConfig = _SP.DataManager:GetTableRowByID(ItemTableType, ItemID)
  if not GiftItemConfig then
    _SP.Logger.LogWarn("SM_BW_SelectGiftUI:ResolveSelectFuncTypeByGiftItemID gift item config not found, ItemID=%s", tostring(ItemID))
    return nil
  end
  if GiftItemConfig.UseType ~= _SP.DataManager.DataEnumTypeConfig.UseEffectType.SelectAward then
    _SP.Logger.LogWarn("SM_BW_SelectGiftUI:ResolveSelectFuncTypeByGiftItemID gift item is not SelectAward, ItemID=%s", tostring(ItemID))
    return nil
  end
  local Param = GiftItemConfig.Param
  if type(Param) ~= "table" then
    _SP.Logger.LogWarn("SM_BW_SelectGiftUI:ResolveSelectFuncTypeByGiftItemID Param must be a table, ItemID=%s, ParamType=%s", tostring(ItemID), type(Param))
    return nil
  end
  local SegmentCount = #Param
  if SegmentCount < 3 or 0 ~= (SegmentCount - 1) % 2 then
    _SP.Logger.LogWarn("SM_BW_SelectGiftUI:ResolveSelectFuncTypeByGiftItemID Param format invalid, ItemID=%s, SegmentCount=%s", tostring(ItemID), tostring(SegmentCount))
    return nil
  end
  local FirstCandidateID = Param[2]
  if type(FirstCandidateID) ~= "number" or FirstCandidateID <= 0 or 0 ~= FirstCandidateID % 1 then
    _SP.Logger.LogWarn("SM_BW_SelectGiftUI:ResolveSelectFuncTypeByGiftItemID invalid first candidate id, ItemID=%s, Value=%s", tostring(ItemID), tostring(FirstCandidateID))
    return nil
  end
  if self.ItemTableReader then
    return self.ItemTableReader:GetItemTypeByID(FirstCandidateID)
  end
  return nil
end

return SM_BW_SelectGiftUI
