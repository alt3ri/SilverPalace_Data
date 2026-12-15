local s_CSM_AffinityInviteSendGift = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_AffinityInviteSendGift:OnConstruct()
  self.CurrentCharacterUniqueID = 0
  self.CurrentCharacterID = 0
  self.CurrentCharacterAffinityData = nil
  self.CurrentUIAffinityProgressData = nil
  self.CharacterMaxSendGiftTimes = 0
  self.CharacterRemainingExtraGiftTimes = 0
  self.MaxSendGiftTimes = 0
  self.RemainingGiftTimes = 0
  self.CharacterRemainingGiftTimes = 0
  self.TaskGiftQuota = 0
  self.EffectiveRemainingGiftTimes = 0
  self.AffinityLevelAndExpDatas = nil
  self.PreferGiftsData = {}
  self.BagGiftItemList = {}
  self.SelectGiftItemList = {}
  self.ReturnGiftItemList = {}
  self.OnAffinityGiftUISystemDataChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_AffinityInviteSendGift:OnInitialize()
  self.AffinityModule = self:GetOtherSubModule("Affinity")
  self.AffinitySystem = self.AffinityModule:GetAffinitySystem()
  self.BindIDOnAllAffinityChanged = self.AffinityModule:RegisterOnAllAffinityChanged(self, self.OnAllAffinityChanged)
  self.BindIDOnAffinityChanged = self.AffinityModule:RegisterOnAffinityChanged(self, self.OnAffinityChanged)
  self.BindIDRecvSendGiftResult = self.AffinityModule:RegisterOnRecvSendGiftResult(self, self.OnRecvSendGiftResult)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_AffinityInviteSendGift:OnInitialize PlayerDetailDataModule is nil")
  end
  self.BagDataSystem = self.PlayerDetailDataModule and self.PlayerDetailDataModule:GetSubModuleSystem("BagData")
  if not self.BagDataSystem then
    _SP.Logger.LogWarn("s_CSM_AffinityInviteSendGift:OnInitialize BagDataSystem is nil")
  end
  self.BindIDOnBagItemChanged = self.PlayerDetailDataModule:RegisterOnBagItemChanged(self, self.OnBagItemChanged)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetDisConnectedHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnNetDisconnected)
  self.NetOnEstablishHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnNetEstablish)
end

function s_CSM_AffinityInviteSendGift:OnUnInitialize()
  if self.AffinityModule then
    if self.BindIDOnAllAffinityChanged then
      self.AffinityModule:UnRegisterOnAllAffinityChanged(self.BindIDOnAllAffinityChanged)
      self.BindIDOnAllAffinityChanged = nil
    end
    if self.BindIDOnAffinityChanged then
      self.AffinityModule:UnRegisterOnAffinityChanged(self.BindIDOnAffinityChanged)
      self.BindIDOnAffinityChanged = nil
    end
    if self.BindIDRecvSendGiftResult then
      self.AffinityModule:UnRegisterOnRecvSendGiftResult(self.BindIDRecvSendGiftResult)
      self.BindIDRecvSendGiftResult = nil
    end
  end
  if self.NetDisConnectedHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NetDisConnectedHandle)
    self.NetDisConnectedHandle = nil
  end
  if self.NetOnEstablishHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishHandle)
    self.NetOnEstablishHandle = nil
  end
end

function s_CSM_AffinityInviteSendGift:OnNetDisconnected()
  _SP.Logger.Log("[AffinityGiftUI] s_CSM_AffinityInviteSendGift:OnNetDisconnected")
end

function s_CSM_AffinityInviteSendGift:OnNetEstablish()
  _SP.Logger.Log("[AffinityGiftUI] s_CSM_AffinityInviteSendGift:OnNetEstablish")
  if self.AffinityModule then
    self.AffinityModule:ReqAllAffinityInfo()
  end
end

function s_CSM_AffinityInviteSendGift:OnAllAffinityChanged()
  _SP.Logger.Log("s_CSM_AffinityInviteSendGift:OnAllAffinityChanged")
  if self.CurrentCharacterUniqueID > 0 then
    self:UpdateCurrentCharacterAffinityData()
    if self.CurrentCharacterAffinityData then
      self.OldLevelWhenActiveSystem = self.CurrentCharacterAffinityData.Level or 0
      self.OldExpWhenActiveSystem = self.CurrentCharacterAffinityData.Exp or 0
    end
    self:UpdateCurrentAffinityProgressData()
    self.OnAffinityGiftUISystemDataChanged:Broadcast()
  end
end

function s_CSM_AffinityInviteSendGift:OnAffinityChanged(UniqueID, CharacterID)
  local AffinityData = self.AffinityModule:GetAffinityData(UniqueID)
  if not AffinityData then
    _SP.Logger.LogWarn(" s_CSM_AffinityInviteSendGift:OnAffinityChanged cant find AffinityData, UniqueID:%d", UniqueID)
    return
  end
  if UniqueID == self.CurrentCharacterUniqueID then
    self:UpdateCurrentCharacterAffinityData()
    self:UpdateCurrentAffinityProgressData()
    self.OnAffinityGiftUISystemDataChanged:Broadcast()
  end
end

function s_CSM_AffinityInviteSendGift:OnRecvSendGiftResult(UniqueID, bHasPreferGift, GiftItemList)
  if UniqueID ~= self.CurrentCharacterUniqueID then
    _SP.Logger.LogWarn("s_CSM_AffinityInviteSendGift:OnRecvSendGiftResult uniqueid:%d ~= self.CurrentCharacterUniqueID:%d ", UniqueID, self.CurrentCharacterUniqueID)
    return
  end
  self:InitAffinityGiftUISystem()
  self.OnAffinityGiftUISystemDataChanged:Broadcast()
  local bHasReturnGift = _SP.SPUtil.CountTableNum(GiftItemList) > 0
  self.ReturnGiftItemList = GiftItemList
end

function s_CSM_AffinityInviteSendGift:OnBagItemChanged(ChangedItemDataList)
  self:UpdateAffinityGiftItemList()
end

function s_CSM_AffinityInviteSendGift:InitAffinityGiftUISystem()
  self:UpdateCurrentCharacterAffinityData()
  self:UpdateCurrentAffinityProgressData()
  self:UpdateAffinityGiftItemList()
end

function s_CSM_AffinityInviteSendGift:UpdateCurrentCharacterAffinityData()
  self.CurrentCharacterAffinityData = self.AffinityModule:GetAffinityData(self.CurrentCharacterUniqueID)
  if not self.CurrentCharacterAffinityData then
    _SP.Logger.LogError("s_CSM_AffinityInviteSendGift:InitAffinityGiftSystem cant find AffinityData UniqueID:%d", self.CurrentCharacterUniqueID)
    return
  end
  self.CurrentCharacterID = self.CurrentCharacterAffinityData.CharacterID
  self.MaxSendGiftTimes = self.AffinitySystem:GetMaxSendGiftTimes()
  self.CharacterMaxSendGiftTimes = self.AffinitySystem:GetCharacterMaxSendGiftTimes()
  self.CurSendGiftTimes = self.AffinitySystem:GetCurSendGiftTimes()
  self.RemainingGiftTimes = self.AffinitySystem:GetRemainingSendGiftTimes()
  self.CharacterRemainingExtraGiftTimes = self.CurrentCharacterAffinityData.RemainingExtraGiftTimes
  self.CharacterRemainingGiftTimes = self.CurrentCharacterAffinityData.RemainingGiftTimes
  self.TaskGiftQuota = self.AffinitySystem:GetTaskGiftQuota(self.CurrentCharacterID)
  self.EffectiveRemainingGiftTimes = math.max(0, math.min(self.RemainingGiftTimes, self.CharacterRemainingGiftTimes + self.CharacterRemainingExtraGiftTimes)) + self.TaskGiftQuota
  self.PreferGiftsData = self.AffinitySystem:GetCharacterPreferGiftsData(self.CurrentCharacterID)
end

function s_CSM_AffinityInviteSendGift:UpdateCurrentAffinityProgressData()
  if not self.CurrentCharacterAffinityData then
    _SP.Logger.LogError("s_CSM_AffinityInviteSendGift:UpdateCurrentCharacterDisplayData cant find AffinityData UniqueID:%d", self.CurrentCharacterUniqueID)
    return
  end
  self.CurrentUIAffinityProgressData = {
    UniqueID = self.CurrentCharacterAffinityData.UniqueID,
    CharacterID = self.CurrentCharacterID,
    Level = self.CurrentCharacterAffinityData.Level,
    Progress = 0,
    CurrentExp = self.CurrentCharacterAffinityData.Exp,
    MaxExp = 0,
    bMaxLevel = self.CurrentCharacterAffinityData.bMaxLevel,
    bNeedFinishTask = false,
    BreakTaskID = 0,
    ExpAddition = 0,
    bLostExp = false,
    bValid = false
  }
  local P_AffinityLevel = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityLevel)
  if not P_AffinityLevel then
    _SP.Logger.LogCfgError("P_AffinityLevel", nil, nil, "s_CSM_AffinityInviteSendGift:UpdateCurrentCharacterDisplayData P_AffinityLevel is nil")
    return
  end
  self.AffinityLevelAndExpDatas = {}
  local MaxAffinityLevel = 0
  for _, ConfigRow in pairs(P_AffinityLevel) do
    if ConfigRow.CharacterID == self.CurrentCharacterID and ConfigRow.Level >= self.CurrentCharacterAffinityData.Level then
      MaxAffinityLevel = math.max(MaxAffinityLevel, ConfigRow.Level)
      local AffinityLevelExpCfgData = {
        Level = ConfigRow.Level,
        MaxExp = ConfigRow.Exp,
        bMaxLevel = ConfigRow.Level >= self.AffinityModule:GetMaxAffinityLevel(),
        bNeedFinishTask = ConfigRow.BreakTaskId and ConfigRow.BreakTaskId > 0 or false,
        BreakTaskID = ConfigRow.BreakTaskId or 0
      }
      self.AffinityLevelAndExpDatas[#self.AffinityLevelAndExpDatas + 1] = AffinityLevelExpCfgData
    end
  end
  table.sort(self.AffinityLevelAndExpDatas, function(A, B)
    return A.Level < B.Level
  end)
  self.CurrentUIAffinityProgressData = self.AffinityModule:GetUIAffinityProgressData(self.CurrentCharacterUniqueID)
  if not self.CurrentUIAffinityProgressData.bValid then
    _SP.Logger.LogWarn("s_CSM_AffinityInviteSendGift:UpdateCurrentAffinityProgressData progress data is not valid UniqueID:%d, CharacterID:%d, Level:%d", self.CurrentCharacterAffinityData.UniqueID, self.CurrentCharacterAffinityData.CharacterID, self.CurrentCharacterAffinityData.Level)
  end
  if self.CurrentUIAffinityProgressData.bMaxLevel then
    _SP.Logger.LogFormat("s_CSM_AffinityInviteSendGift:UpdateCurrentAffinityProgressData current character is max affinity level  UniqueID:%d, CharacterID:%d, Level:%d, Progress:%.2f", self.CurrentCharacterAffinityData.UniqueID, self.CurrentCharacterAffinityData.CharacterID, self.CurrentCharacterAffinityData.Level, self.CurrentUIAffinityProgressData.Progress)
  end
end

function s_CSM_AffinityInviteSendGift:CalculateExpAddition(GiftItemList)
  if not self.CurrentCharacterAffinityData then
    _SP.Logger.LogWarn("s_CSM_AffinityInviteSendGift:CalculateExpAddition cant find AffinityData UniqueID:%d", self.CurrentCharacterUniqueID)
    return 0
  end
  if not GiftItemList then
    _SP.Logger.LogWarn("s_CSM_AffinityInviteSendGift:CalculateExpAddition GiftItemList is nil UniqueID:%d", self.CurrentCharacterUniqueID)
    return 0
  end
  local RemainingExtraGiftTimes = self.CharacterRemainingExtraGiftTimes
  local TotalGiftTimes = self:GetEffectiveRemainingGiftTimes()
  if TotalGiftTimes <= 0 then
    _SP.Logger.LogWarn("s_CSM_AffinityInviteSendGift:CalculateExpAddition TotalGiftTimes <= 0 UniqueID:%d", self.CurrentCharacterUniqueID)
    return 0
  end
  local bHasPreferGift, ValidGiftItemList = self:FilterValidGiftItemList(GiftItemList)
  if not ValidGiftItemList then
    _SP.Logger.LogWarn("s_CSM_AffinityInviteSendGift:CalculateExpAddition ValidGiftItemList is nil UniqueID:%d", self.CurrentCharacterUniqueID)
    return 0
  end
  local TempSendTimes = 0
  local TotalExpAddition = 0
  local ExtraExpRate = self.AffinitySystem:GetExtraExpRate()
  for _, AffinityGiftItem in ipairs(ValidGiftItemList) do
    if TotalGiftTimes < TempSendTimes then
      break
    end
    for SendCount = 1, AffinityGiftItem.ItemCount do
      local ExpAddtion = AffinityGiftItem.AffinityExp
      if RemainingExtraGiftTimes > 0 then
        RemainingExtraGiftTimes = RemainingExtraGiftTimes - 1
        ExpAddtion = ExpAddtion * (1 + ExtraExpRate)
      end
      TotalExpAddition = TotalExpAddition + ExpAddtion
      TempSendTimes = TempSendTimes + 1
      if TotalGiftTimes <= TempSendTimes then
        break
      end
    end
  end
  return TotalExpAddition
end

function s_CSM_AffinityInviteSendGift:FilterValidGiftItemList(GiftItemList)
  local P_AffinityGift = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityGift)
  if not P_AffinityGift then
    _SP.Logger.LogCfgError("P_AffinityGift", self.CurrentCharacterUniqueID, nil, "s_CSM_AffinityInviteSendGift:FilterValidGiftItemList P_AffinityGift is nil, CharacterUniqueID=%s", tostring(self.CurrentCharacterUniqueID))
    return false, nil
  end
  local bHasPreferGift = false
  local ValidGiftItemList = {}
  for _, v in pairs(GiftItemList) do
    local AffinityCommonItem = v
    if AffinityCommonItem.ItemID > 0 and AffinityCommonItem.ItemCount > 0 then
      local BagItemData = self.BagDataSystem:GetItemDataByID(AffinityCommonItem.ItemID)
      if not BagItemData then
        _SP.Logger.LogWarn("s_CSM_AffinityInviteSendGift:FilterValidGiftItemList cant find gift item in BagData, ItemID:%d ", AffinityCommonItem.ItemID)
      else
        local AffinityGiftItem = {}
        AffinityGiftItem.ItemID = AffinityCommonItem.ItemID
        if AffinityCommonItem.ItemCount > BagItemData.item_num then
          _SP.Logger.LogFormat("s_CSM_AffinityInviteSendGift:FilterValidGiftItemList gift item count > item_num in bag, ItemID:%d, ItemCount:%d, item_num:%d", AffinityCommonItem.ItemID, AffinityCommonItem.ItemCount, BagItemData.item_num)
          AffinityGiftItem.ItemCount = BagItemData.item_num
        else
          AffinityGiftItem.ItemCount = AffinityCommonItem.ItemCount
        end
        AffinityGiftItem.Rare = BagItemData.Rare
        if self.PreferGiftsData and self.PreferGiftsData[AffinityCommonItem.ItemID] then
          bHasPreferGift = true
          AffinityGiftItem.bPreferGift = true
          AffinityGiftItem.AffinityExp = self.PreferGiftsData[AffinityCommonItem.ItemID] or 0
        else
          AffinityGiftItem.bPreferGift = false
          if P_AffinityGift[AffinityCommonItem.ItemID] then
            AffinityGiftItem.AffinityExp = P_AffinityGift[AffinityCommonItem.ItemID].BasicValue
          else
            _SP.Logger.LogWarn("s_CSM_AffinityInviteSendGift:FilterValidGiftItemList cant find gift item in P_AffinityGift, ItemID:%d ", AffinityCommonItem.ItemID)
            AffinityGiftItem.AffinityExp = 0
          end
        end
        ValidGiftItemList[#ValidGiftItemList + 1] = AffinityGiftItem
      end
    else
      _SP.Logger.LogWarn("s_CSM_AffinityInviteSendGift:CalculateExpAddition gift item is invalid, ItemID:%d, ItemCount:%d", AffinityCommonItem.ItemID, AffinityCommonItem.ItemCount)
    end
  end
  if #ValidGiftItemList > 0 then
    table.sort(ValidGiftItemList, self.SortCommonAffinityGiftItemListFunc)
  end
  return bHasPreferGift, ValidGiftItemList
end

function s_CSM_AffinityInviteSendGift:GetPreviewUIAffinityProgressData(GiftItemList)
  local PreviewUIAffinityProgressData = _SP.DeepCopyTable(self.CurrentUIAffinityProgressData, {})
  PreviewUIAffinityProgressData.bValid = false
  if not self.CurrentCharacterAffinityData then
    _SP.Logger.LogWarn("s_CSM_AffinityInviteSendGift:GetPreviewUIAffinityProgressData cant find AffinityData UniqueID:%d", self.CurrentCharacterUniqueID)
    return PreviewUIAffinityProgressData
  end
  if not GiftItemList then
    _SP.Logger.LogWarn("s_CSM_AffinityInviteSendGift:GetPreviewUIAffinityProgressData GiftItemList is nil UniqueID:%d", self.CurrentCharacterUniqueID)
    return PreviewUIAffinityProgressData
  end
  if self.CurrentUIAffinityProgressData.bMaxLevel then
    PreviewUIAffinityProgressData.bValid = true
    PreviewUIAffinityProgressData.bMaxLevel = true
    PreviewUIAffinityProgressData.Progress = 1
    PreviewUIAffinityProgressData.CurrentExp = 0
    PreviewUIAffinityProgressData.MaxExp = 0
    PreviewUIAffinityProgressData.ExpAddition = 0
    PreviewUIAffinityProgressData.bNeedFinishTask = false
    PreviewUIAffinityProgressData.bLostExp = true
    PreviewUIAffinityProgressData.BreakTaskID = 0
    _SP.Logger.LogFormat("s_CSM_AffinityInviteSendGift:GetPreviewUIAffinityProgressData Affinity CharacterID:%d, UniqueID:%d, Already at Max Level:%d, CurrentExp:%d, MaxExp:%d, Progress:%.2f, bNeedFinishTask:%s, BreakTaskID:%d", self.CurrentCharacterID, self.CurrentCharacterUniqueID, PreviewUIAffinityProgressData.Level, PreviewUIAffinityProgressData.CurrentExp, PreviewUIAffinityProgressData.MaxExp, PreviewUIAffinityProgressData.Progress, tostring(PreviewUIAffinityProgressData.bNeedFinishTask), PreviewUIAffinityProgressData.BreakTaskID)
    return PreviewUIAffinityProgressData, 0
  end
  local TotalExpAddition = self:CalculateExpAddition(GiftItemList)
  if TotalExpAddition <= 0 then
    _SP.Logger.LogWarn("s_CSM_AffinityInviteSendGift:GetPreviewUIAffinityProgressData TotalExpAddition <= 0 UniqueID:%d", self.CurrentCharacterUniqueID)
    return PreviewUIAffinityProgressData
  end
  local RemainingExp = TotalExpAddition
  local ActualExpAddition = 0
  PreviewUIAffinityProgressData.bValid = true
  for _, v in ipairs(self.AffinityLevelAndExpDatas) do
    local AffinityLevelExpCfgData = v
    if self.CurrentCharacterAffinityData.Level == AffinityLevelExpCfgData.Level then
      if AffinityLevelExpCfgData.bNeedFinishTask and not self:IsBreakTaskFinished(AffinityLevelExpCfgData.BreakTaskID) then
        PreviewUIAffinityProgressData.Level = AffinityLevelExpCfgData.Level
        PreviewUIAffinityProgressData.CurrentExp = 0
        PreviewUIAffinityProgressData.Progress = 1
        PreviewUIAffinityProgressData.MaxExp = AffinityLevelExpCfgData.MaxExp
        PreviewUIAffinityProgressData.bNeedFinishTask = true
        PreviewUIAffinityProgressData.BreakTaskID = AffinityLevelExpCfgData.BreakTaskID
        break
      end
      if self.CurrentCharacterAffinityData.Exp < AffinityLevelExpCfgData.MaxExp then
        if RemainingExp < AffinityLevelExpCfgData.MaxExp - self.CurrentCharacterAffinityData.Exp then
          PreviewUIAffinityProgressData.Level = AffinityLevelExpCfgData.Level
          PreviewUIAffinityProgressData.CurrentExp = self.CurrentCharacterAffinityData.Exp + RemainingExp
          PreviewUIAffinityProgressData.MaxExp = AffinityLevelExpCfgData.MaxExp
          PreviewUIAffinityProgressData.Progress = PreviewUIAffinityProgressData.CurrentExp / PreviewUIAffinityProgressData.MaxExp
          PreviewUIAffinityProgressData.bNeedFinishTask = false
          PreviewUIAffinityProgressData.BreakTaskID = 0
          PreviewUIAffinityProgressData.bMaxLevel = AffinityLevelExpCfgData.bMaxLevel
          ActualExpAddition = RemainingExp
          RemainingExp = 0
          break
        else
          ActualExpAddition = AffinityLevelExpCfgData.MaxExp - self.CurrentCharacterAffinityData.Exp
          RemainingExp = RemainingExp - (AffinityLevelExpCfgData.MaxExp - self.CurrentCharacterAffinityData.Exp)
        end
      end
    elseif self.CurrentCharacterAffinityData.Level < AffinityLevelExpCfgData.Level then
      if RemainingExp < 0 then
        break
      end
      if AffinityLevelExpCfgData.bMaxLevel then
        PreviewUIAffinityProgressData.Level = AffinityLevelExpCfgData.Level
        PreviewUIAffinityProgressData.bMaxLevel = true
        PreviewUIAffinityProgressData.CurrentExp = 0
        PreviewUIAffinityProgressData.MaxExp = AffinityLevelExpCfgData.MaxExp
        PreviewUIAffinityProgressData.Progress = 1
        PreviewUIAffinityProgressData.ExpAddition = 0
        PreviewUIAffinityProgressData.bNeedFinishTask = false
        PreviewUIAffinityProgressData.BreakTaskID = 0
        break
      end
      if AffinityLevelExpCfgData.bNeedFinishTask and not self:IsBreakTaskFinished(AffinityLevelExpCfgData.BreakTaskID) then
        PreviewUIAffinityProgressData.Level = AffinityLevelExpCfgData.Level
        PreviewUIAffinityProgressData.CurrentExp = 0
        PreviewUIAffinityProgressData.Progress = 0
        PreviewUIAffinityProgressData.MaxExp = AffinityLevelExpCfgData.MaxExp
        PreviewUIAffinityProgressData.bNeedFinishTask = true
        PreviewUIAffinityProgressData.BreakTaskID = AffinityLevelExpCfgData.BreakTaskID
        break
      else
        PreviewUIAffinityProgressData.Level = AffinityLevelExpCfgData.Level
        PreviewUIAffinityProgressData.MaxExp = AffinityLevelExpCfgData.MaxExp
        PreviewUIAffinityProgressData.bNeedFinishTask = false
        PreviewUIAffinityProgressData.BreakTaskID = 0
        PreviewUIAffinityProgressData.bMaxLevel = AffinityLevelExpCfgData.bMaxLevel
        if RemainingExp >= AffinityLevelExpCfgData.MaxExp then
          ActualExpAddition = ActualExpAddition + AffinityLevelExpCfgData.MaxExp
          RemainingExp = RemainingExp - AffinityLevelExpCfgData.MaxExp
          PreviewUIAffinityProgressData.Progress = 1
          PreviewUIAffinityProgressData.CurrentExp = AffinityLevelExpCfgData.MaxExp
        else
          ActualExpAddition = ActualExpAddition + RemainingExp
          if AffinityLevelExpCfgData.bMaxLevel then
            PreviewUIAffinityProgressData.CurrentExp = AffinityLevelExpCfgData.MaxExp
            PreviewUIAffinityProgressData.Progress = 1
          else
            PreviewUIAffinityProgressData.CurrentExp = RemainingExp
            PreviewUIAffinityProgressData.Progress = RemainingExp / AffinityLevelExpCfgData.MaxExp
          end
          RemainingExp = 0
          break
        end
      end
    end
  end
  PreviewUIAffinityProgressData.ExpAddition = ActualExpAddition
  PreviewUIAffinityProgressData.bLostExp = TotalExpAddition > ActualExpAddition
  _SP.Logger.LogFormat("s_CSM_AffinityInviteSendGift:GetPreviewUIAffinityProgressData Affinity TotalExpAddition:%d, ActualExpAddition:%d, bLostExp:%s, CharacterID:%d, UniqueID:%d, CurrentLevel:%d, CurrentExp:%d, Progress:%.2f, NewLevel:%d, NewExp:%d, NewProgress:%.2f, bNeedFinishTask:%s, BreakTaskID:%d", TotalExpAddition, ActualExpAddition, tostring(PreviewUIAffinityProgressData.bLostExp), self.CurrentCharacterID, self.CurrentCharacterUniqueID, self.CurrentCharacterAffinityData.Level, self.CurrentCharacterAffinityData.Exp, self.CurrentUIAffinityProgressData.Progress, PreviewUIAffinityProgressData.Level, PreviewUIAffinityProgressData.CurrentExp, PreviewUIAffinityProgressData.Progress, tostring(PreviewUIAffinityProgressData.bNeedFinishTask), PreviewUIAffinityProgressData.BreakTaskID)
  return PreviewUIAffinityProgressData
end

function s_CSM_AffinityInviteSendGift:UpdateAffinityGiftItemList()
  self.BagGiftItemList = self.PlayerDetailDataModule:GetItemListByShowType(self.ParentSubModule.SubModuleConfig.AffinityItemTypeList)
  self:SortBagGiftItemList(self.BagGiftItemList)
end

function s_CSM_AffinityInviteSendGift:SortBagGiftItemList(BagGiftItemList)
  if not BagGiftItemList then
    return
  end
  for _, ItemData in ipairs(BagGiftItemList) do
    local ItemID = ItemData.ItemID
    local bPreferGift, AffinityExp = self.AffinitySystem:GetCharacterGiftPreferAndAffinityExp(self.CurrentCharacterID, ItemID)
    ItemData.bCanSendGift = self.AffinityModule:CanSendGiftToCharacter(self.CurrentCharacterID, ItemID)
    ItemData.bPreferGift = bPreferGift
    ItemData.AffinityExp = AffinityExp
  end
  table.sort(BagGiftItemList, self.SortBagItemDataGiftItemListFunc)
end

function s_CSM_AffinityInviteSendGift.SortBagItemDataGiftItemListFunc(A, B)
  if A.bCanSendGift ~= B.bCanSendGift then
    return A.bCanSendGift
  elseif A.bPreferGift ~= B.bPreferGift then
    return A.bPreferGift
  elseif A.AffinityExp ~= B.AffinityExp then
    return A.AffinityExp > B.AffinityExp
  elseif A.Rare ~= B.Rare then
    return A.Rare > B.Rare
  elseif A.item_num ~= B.item_num then
    return A.item_num > B.item_num
  else
    return A.ItemID < B.ItemID
  end
end

function s_CSM_AffinityInviteSendGift.SortCommonAffinityGiftItemListFunc(A, B)
  if A.bPreferGift ~= B.bPreferGift then
    return A.bPreferGift
  elseif A.AffinityExp ~= B.AffinityExp then
    return A.AffinityExp > B.AffinityExp
  elseif A.Rare ~= B.Rare then
    return A.Rare > B.Rare
  elseif A.ItemCount ~= B.ItemCount then
    return A.ItemCount > B.ItemCount
  else
    return A.ItemID < B.ItemID
  end
end

function s_CSM_AffinityInviteSendGift:HandleAffinityChangedUINotify(UpdateType, OldLevel, OldExp)
  if not self.CurrentCharacterAffinityData then
    return
  end
  local CurrentAffinityLevel = self.CurrentCharacterAffinityData.Level
  local CurrentAffinityExp = self.CurrentCharacterAffinityData.Exp
  local CurrentCharacterID = self.CurrentCharacterID
  if CurrentAffinityLevel ~= OldLevel or CurrentAffinityExp ~= OldExp then
    local AffinityHUDTipsData = {
      CharacterID = CurrentCharacterID,
      OldLevel = OldLevel,
      OldExp = OldExp,
      NewLevel = CurrentAffinityLevel,
      NewExp = CurrentAffinityExp,
      UpdateType = UpdateType,
      bLevelChanged = OldLevel < CurrentAffinityLevel,
      bTeamTipsStyle = false,
      TeamExpAddition = 0,
      ExpAddition = self.AffinitySystem:CalcAffinityExpAddition(CurrentCharacterID, OldLevel, OldExp, CurrentAffinityLevel, CurrentAffinityExp),
      bMaxLevel = CurrentAffinityLevel >= self.AffinitySystem:GetMaxAffinityLevel()
    }
    self.AffinitySystem:PushAffinityHUDTips(AffinityHUDTipsData)
  end
end

function s_CSM_AffinityInviteSendGift:TryShowReturnGiftPopup()
  if not self.ReturnGiftItemList or #self.ReturnGiftItemList <= 0 then
    return
  end
  _SP.Logger.LogFormat("s_CSM_AffinityInviteSendGift:TryShowReturnGiftPopup ReturnGiftItemList.Num :%d", #self.ReturnGiftItemList)
  self.AffinityModule:TrackDataReport_Affinity_GiftReturn({
    fav_character_id = self.CurrentCharacterID,
    trigger_condition = "",
    favorability_level = self.CurrentCharacterAffinityData and self.CurrentCharacterAffinityData.Level or 0
  })
  local DisplayRewardItems = {}
  for _, GiftItem in ipairs(self.ReturnGiftItemList) do
    local ItemID = GiftItem.ItemID
    local ItemCount = GiftItem.ItemCount
    local ItemInfo = self:GetOtherSubModule("ItemTableReader"):GetItemInfoById(ItemID)
    if ItemInfo then
      local DisplayRewardItem = {
        id = ItemID,
        num = ItemCount,
        Rare = ItemInfo.Rare
      }
      DisplayRewardItems[#DisplayRewardItems + 1] = DisplayRewardItem
    else
      _SP.Logger.LogWarn("s_CSM_AffinityInviteSendGift:TryShowReturnGiftPopup cant find ItemInfo ItemID:%d", ItemID)
    end
  end
  local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if SystemFunctionController and #DisplayRewardItems > 0 then
    SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", DisplayRewardItems, "ObtainItemsUI")
  end
  self.ReturnGiftItemList = {}
end

function s_CSM_AffinityInviteSendGift:SetCurrentCharacterUniqueID(CharacterUID)
  if self.CurrentCharacterUniqueID == CharacterUID then
    _SP.Logger.LogWarn("[AffinityInvite] s_CSM_AffinityInviteSendGift:SetCurrentCharacterUniqueID CharacterUID is not changed")
    return
  end
  self.CurrentCharacterUniqueID = CharacterUID
  self:InitAffinityGiftUISystem()
end

function s_CSM_AffinityInviteSendGift:IsBreakTaskFinished(BreakTaskID)
  return self.AffinitySystem:IsBreakTaskFinished(BreakTaskID)
end

function s_CSM_AffinityInviteSendGift:GetCurrentUIAffinityProgressData()
  if self.CurrentUIAffinityProgressData then
    return _SP.DeepCopyTable(self.CurrentUIAffinityProgressData, {})
  end
  return nil
end

function s_CSM_AffinityInviteSendGift:GetCurrentCharacterID()
  return self.CurrentCharacterID
end

function s_CSM_AffinityInviteSendGift:GetPreferGiftsData()
  if self.PreferGiftsData then
    return _SP.DeepCopyTable(self.PreferGiftsData, {})
  end
  return nil
end

function s_CSM_AffinityInviteSendGift:GetCharacterMaxSendGiftTimes()
  return self.CharacterMaxSendGiftTimes
end

function s_CSM_AffinityInviteSendGift:GetCharacterRemainingSendGiftTimes()
  return self.CharacterRemainingGiftTimes
end

function s_CSM_AffinityInviteSendGift:GetCharacterRemainingExtraGiftTimes()
  return self.CharacterRemainingExtraGiftTimes
end

function s_CSM_AffinityInviteSendGift:GetRemainingGiftTimes()
  return self.RemainingGiftTimes
end

function s_CSM_AffinityInviteSendGift:GetEffectiveRemainingGiftTimes()
  return self.EffectiveRemainingGiftTimes or 0
end

function s_CSM_AffinityInviteSendGift:GetBagGiftItemList()
  return _SP.DeepCopyTable(self.BagGiftItemList, {})
end

function s_CSM_AffinityInviteSendGift:ReqSendGift(GiftItemList, bInvite, InviteSessionID)
  if self.AffinityModule then
    self.AffinityModule:ReqSendGift(self.CurrentCharacterUniqueID, GiftItemList, bInvite, InviteSessionID)
  else
    _SP.Logger.LogError("s_CSM_AffinityInviteSendGift:ReqSendGift AffinityModule is nil!")
  end
end

function s_CSM_AffinityInviteSendGift:RegisterOnAffinityGiftUISystemDataChanged(luaObject, callback, ...)
  return self.OnAffinityGiftUISystemDataChanged:Register(luaObject, callback, ...)
end

function s_CSM_AffinityInviteSendGift:UnRegisterOnAffinityGiftUISystemDataChanged(bindID)
  self.OnAffinityGiftUISystemDataChanged:UnRegister(bindID)
end

return s_CSM_AffinityInviteSendGift
