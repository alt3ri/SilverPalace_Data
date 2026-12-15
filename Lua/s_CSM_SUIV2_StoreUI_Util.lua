local s_CSM_SUIV2_StoreUI_Util = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SUIV2_StoreUI_Util:OnConstruct(waitingList)
  self.CacheGoodsBoxType = nil
  self.GoodsListPanelLuaObject = nil
  self.RefreshTimer = 0
  self.RefreshTime = 3600
  self.DefaultRefreshTime = 3600
  self.Delegate_GoodsListRefreshByIntervalTime = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_SUIV2_StoreUI_Util:OnInitialize(waitingList)
end

function s_CSM_SUIV2_StoreUI_Util:OnInitializeNetworkData(waitingList)
end

function s_CSM_SUIV2_StoreUI_Util:OnActive()
end

function s_CSM_SUIV2_StoreUI_Util:OnClear(waitingList)
end

function s_CSM_SUIV2_StoreUI_Util:OnUnInitialize()
  if self.Delegate_GoodsListRefreshByIntervalTime then
    self.Delegate_GoodsListRefreshByIntervalTime:RemoveAll()
    self.Delegate_GoodsListRefreshByIntervalTime = nil
  end
  self.CacheGoodsBoxType = nil
  self.GoodsListPanelLuaObject = nil
end

function s_CSM_SUIV2_StoreUI_Util:RegisterDelegate_GoodsListRefreshByIntervalTime(luaobject, callback, ...)
  return self.Delegate_GoodsListRefreshByIntervalTime:Register(luaobject, callback, ...)
end

function s_CSM_SUIV2_StoreUI_Util:UnRegisterDelegate_GoodsListRefreshByIntervalTime(bindId)
  self.Delegate_GoodsListRefreshByIntervalTime:UnRegister(bindId)
end

function s_CSM_SUIV2_StoreUI_Util:OnCoreTick(DeltaTime)
  if self.RefreshTimer < self.RefreshTime then
    self.RefreshTimer = self.RefreshTimer + DeltaTime
    return
  end
  self.RefreshTimer = 0
  self.Delegate_GoodsListRefreshByIntervalTime:Broadcast()
end

function s_CSM_SUIV2_StoreUI_Util:RegisterGoodsUMGByType(GoodsBoxType, GoodsListWidgetName, ParentWidget, Widget_Slot)
  if not GoodsBoxType or not GoodsListWidgetName then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Util:RegisterGoodsUMGByType GoodsBoxType or GoodsListWidgetName is nil")
    return false
  end
  if self.CacheGoodsBoxType == GoodsBoxType and self.GoodsListPanelLuaObject then
    return true
  end
  local TargetGoodsListLuaObject = self.ParentSubModule.ViewModel:GetWidgetLuaObject(GoodsListWidgetName)
  if nil == TargetGoodsListLuaObject then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Util:RegisterGoodsUMGByType TargetGoodsListLuaObject is nil, Name=" .. tostring(GoodsListWidgetName))
    return false
  end
  self:ResetRefreshTime()
  self:UnRegisterGoodsUMG(Widget_Slot)
  self:RegisterGoodsUMG(ParentWidget, Widget_Slot, TargetGoodsListLuaObject)
  self.CacheGoodsBoxType = GoodsBoxType
  return true
end

function s_CSM_SUIV2_StoreUI_Util:RegisterExternalPageUMG(GoodsBoxType, TargetLuaObject, ViewModel, ParentWidget, Widget_Slot)
  if not (GoodsBoxType and TargetLuaObject) or not TargetLuaObject.WidgetBP then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Util:RegisterExternalPageUMG GoodsBoxType or TargetLuaObject is nil")
    return false
  end
  if self.CacheGoodsBoxType == GoodsBoxType and self.GoodsListPanelLuaObject then
    return true
  end
  self:ResetRefreshTime()
  self:UnRegisterGoodsUMG(Widget_Slot, ViewModel)
  self:RegisterGoodsUMG(ParentWidget, Widget_Slot, TargetLuaObject, ViewModel)
  self.CacheGoodsBoxType = GoodsBoxType
  return true
end

function s_CSM_SUIV2_StoreUI_Util:RegisterGoodsUMG(ParentWidget, Widget_Slot, TargetLuaObject, ViewModel)
  if not (Widget_Slot and ParentWidget and ParentWidget.WidgetBP) or not ParentWidget.WidgetBP:IsValid() then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Util:RegisterGoodsUMG ParentWidget or Widget_Slot is nil")
    return false
  end
  _SP.UIUtil.AddChildToPanel(Widget_Slot, ParentWidget.WidgetBP, ParentWidget.ControllerID, TargetLuaObject.WidgetBP, TargetLuaObject.ControllerID)
  local OpenViewModel = ViewModel or self.ViewModel
  OpenViewModel:OpenWidget(TargetLuaObject.WidgetName)
  self.GoodsListPanelLuaObject = TargetLuaObject
  return true
end

function s_CSM_SUIV2_StoreUI_Util:UnRegisterGoodsUMG(Widget_Slot, ViewModel)
  local PanelLuaObject = self.GoodsListPanelLuaObject
  if Widget_Slot and PanelLuaObject then
    local WidgetBP = PanelLuaObject.WidgetBP
    if WidgetBP and WidgetBP:IsValid() then
      _SP.UIUtil.RemoveChildFromPanel(Widget_Slot, WidgetBP, PanelLuaObject.ControllerID)
    else
      _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Util:UnRegisterGoodsUMG WidgetBP invalid, skip RemoveChildFromPanel WidgetName=" .. tostring(PanelLuaObject.WidgetName))
    end
    local CloseViewModel = ViewModel or self.ViewModel
    CloseViewModel:CloseWidget(PanelLuaObject.WidgetName)
  else
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Util:UnRegisterGoodsUMG GoodsListPanelLuaObject or Widget_Slot is nil")
  end
  self.GoodsListPanelLuaObject = nil
  self.CacheGoodsBoxType = nil
  self.RefreshTimer = 0
end

function s_CSM_SUIV2_StoreUI_Util:ClearMountedGoodsList(Widget_Slot, ViewModel)
  self:ResetRefreshTime()
  self:UnRegisterGoodsUMG(Widget_Slot, ViewModel)
end

function s_CSM_SUIV2_StoreUI_Util:GetMountedGoodsBoxType()
  return self.CacheGoodsBoxType
end

function s_CSM_SUIV2_StoreUI_Util:GetMountedGoodsListPanel()
  return self.GoodsListPanelLuaObject
end

function s_CSM_SUIV2_StoreUI_Util:GetPlayerGameCurrencyNum(CurrencyID)
  local PlayerDetailDataModule = _SP.ModuleManager.CurrentModule:GetSubModule("PlayerDetailDataModule")
  if nil ~= PlayerDetailDataModule then
    return PlayerDetailDataModule:GetItemCount(CurrencyID) or 0
  end
  return 0
end

function s_CSM_SUIV2_StoreUI_Util:HasExceedTime(TargetTime)
  local CurTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if not CurTime or not TargetTime then
    return false
  end
  return TargetTime < CurTime
end

function s_CSM_SUIV2_StoreUI_Util:InTargetTimeRange(StartTime, EndTime)
  local CurTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if not CurTime then
    return false
  end
  if nil ~= StartTime and StartTime > CurTime then
    return false
  end
  if nil ~= EndTime and EndTime < CurTime then
    return false
  end
  return true
end

function s_CSM_SUIV2_StoreUI_Util:GetLastTime(EndTime)
  local OneDayTime = 86400
  local OneHourTime = 3600
  local OneMinTime = 60
  local CurrTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  local DiffSeconds = math.abs(os.difftime(EndTime, CurrTime))
  local Days = math.floor(DiffSeconds / OneDayTime)
  local RemainingSeconds = DiffSeconds % OneDayTime
  local Hours = math.floor(RemainingSeconds / OneHourTime)
  RemainingSeconds = RemainingSeconds % OneHourTime
  local Minutes = math.floor(RemainingSeconds / OneMinTime)
  local Seconds = RemainingSeconds % OneMinTime
  local SuggestedRefreshTime = 3600
  local LastTimeText = self.ParentSubModule.SubModuleConfig.UtilLocalizationText
  local TimeTextID, Arg1, Arg2
  if Days > 0 then
    TimeTextID, Arg1, Arg2 = LastTimeText.LastTimeDayHour, Days, Hours
    SuggestedRefreshTime = math.min(DiffSeconds % OneHourTime, 3600)
  elseif Hours > 0 then
    TimeTextID, Arg1, Arg2 = LastTimeText.LastTimeHourMin, Hours, Minutes
    SuggestedRefreshTime = math.min(DiffSeconds % OneMinTime, 3600)
  elseif Minutes > 0 then
    TimeTextID, Arg1, Arg2 = LastTimeText.LastTimeMinSec, Minutes, Seconds
    SuggestedRefreshTime = 1
  elseif Seconds > 0 then
    TimeTextID, Arg1 = LastTimeText.LastTimeSec, Seconds
    SuggestedRefreshTime = 1
  else
    return nil, 3600
  end
  local TimeTrans = _SP.MultiLanguageManager:GetLanguageTransData(TimeTextID)
  local TimeStr
  if Arg2 then
    TimeStr = UE.USPFunctionLibrary.FormatText_CPP(TimeTrans, Arg1, Arg2)
  else
    TimeStr = UE.USPFunctionLibrary.FormatText_CPP(TimeTrans, Arg1)
  end
  return TimeStr, SuggestedRefreshTime
end

function s_CSM_SUIV2_StoreUI_Util:GetPeriodRefreshEndTime(WholeGoodsInfo)
  if not WholeGoodsInfo.LimitCount or WholeGoodsInfo.LimitCount <= 0 then
    return nil
  end
  local LimitTypeNum = WholeGoodsInfo.LimitType
  local StoreLimitType = _SP.DataManager.DataEnumTypeConfig.StoreLimitType
  if LimitTypeNum == StoreLimitType.Daily then
    return _SP.GameTimeClockSystem:GetDayRefreshTimestamp()
  elseif LimitTypeNum == StoreLimitType.Weekly then
    return _SP.GameTimeClockSystem:GetWeekRefreshTimestamp()
  elseif LimitTypeNum == StoreLimitType.Monthly then
    return _SP.GameTimeClockSystem:GetMonthRefreshTimestamp()
  end
  return nil
end

function s_CSM_SUIV2_StoreUI_Util:localizationTextIDByKey(key)
  local Text = self.ParentSubModule.SubModuleConfig.UtilLocalizationText
  return Text and Text[key] or nil
end

function s_CSM_SUIV2_StoreUI_Util:localizationTextByText(key)
  local TextID = self:localizationTextIDByKey(key)
  return nil ~= TextID and _SP.MultiLanguageManager:GetLanguageTransData(TextID) or nil
end

function s_CSM_SUIV2_StoreUI_Util:GetPeriodRefreshTimeStamp(LimitTypeNum)
  local LimitTypeToTextIdMap = self.ParentSubModule.SubModuleConfig.LimitTypeToTextIdMap
  local TextId = LimitTypeToTextIdMap and LimitTypeToTextIdMap[LimitTypeNum]
  if TextId then
    return _SP.MultiLanguageManager:GetLanguageTransData(TextId)
  end
  return nil
end

function s_CSM_SUIV2_StoreUI_Util:GetGoodsTagType(WholeGoodsInfo)
  local TagType = _SP.DataManager.DataEnumTypeConfig.TagType
  local TagList = {}
  if WholeGoodsInfo.CurrencyType == _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType.FiatCurrency then
    local localPrice = WholeGoodsInfo.CurrencyRealPrice or WholeGoodsInfo.OriginalPrice
    if nil == localPrice then
      TagList[_SP.SPUtil.CountTableNum(TagList) + 1] = TagType.Free
    end
  else
    local localPrice = tonumber(WholeGoodsInfo.OriginalPrice) or 0
    if localPrice <= 0 then
      TagList[_SP.SPUtil.CountTableNum(TagList) + 1] = TagType.Free
    end
  end
  if self:IsTagOn(WholeGoodsInfo.Tag_Discount) then
    TagList[_SP.SPUtil.CountTableNum(TagList) + 1] = TagType.Discount
  end
  if self:IsTagOn(WholeGoodsInfo.Tag_CP_Original) or self:IsTagOn(WholeGoodsInfo.Tag_CP_On_Sale) then
    TagList[_SP.SPUtil.CountTableNum(TagList) + 1] = TagType.GreatValue
  end
  local bNotPurchasable = nil ~= WholeGoodsInfo.RemainingCount and WholeGoodsInfo.RemainingCount <= 0 or WholeGoodsInfo.RequirementMet == false or WholeGoodsInfo.SystemDisable
  if self:IsTagOn(WholeGoodsInfo.Tag_Recommend) and not bNotPurchasable then
    TagList[_SP.SPUtil.CountTableNum(TagList) + 1] = TagType.Recommend
  end
  return TagList
end

function s_CSM_SUIV2_StoreUI_Util:IsTagOn(TagVal)
  if type(TagVal) == "table" then
    return _SP.SPUtil.CountTableNum(TagVal) > 0
  end
  if type(TagVal) == "number" then
    return TagVal > 0
  end
  if type(TagVal) == "string" then
    return "" ~= TagVal
  end
  return true == TagVal
end

function s_CSM_SUIV2_StoreUI_Util:IsGoodsRedDotActive(GoodsID)
  if nil == GoodsID then
    return false
  end
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not RedDotUIModule then
    return false
  end
  local RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  return RedDotUIModule:IsRedDotActive(RedDotConfigType.ChargeGoods, GoodsID) or RedDotUIModule:IsRedDotActive(RedDotConfigType.ChargeGoods_New, GoodsID)
end

function s_CSM_SUIV2_StoreUI_Util:InitItemTagInfo(ItemObj, WholeGoodsInfo)
  local CurItemTagList = self:GetGoodsTagType(WholeGoodsInfo)
  ItemObj.CornerTag_Free:SetVisibility(UE.ESlateVisibility.Collapsed)
  ItemObj.CornerTag_Discount:SetVisibility(UE.ESlateVisibility.Collapsed)
  ItemObj.CornerTag_Multiplier:SetVisibility(UE.ESlateVisibility.Collapsed)
  ItemObj.CornerTag_Recommend:SetVisibility(UE.ESlateVisibility.Collapsed)
  if not CurItemTagList then
    return
  end
  local bGoodsRedDot = self:IsGoodsRedDotActive(WholeGoodsInfo.GoodsId)
  local GoodsTag = _SP.DataManager.DataEnumTypeConfig.TagType
  for _, TagType in ipairs(CurItemTagList) do
    if TagType == GoodsTag.Free and not bGoodsRedDot then
      ItemObj.CornerTag_Free.Text_Free:SetText(self:localizationTextByText("Free") or "")
      ItemObj.CornerTag_Free:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    elseif TagType == GoodsTag.Discount and not bGoodsRedDot then
      ItemObj.CornerTag_Discount:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      local DiscountText = WholeGoodsInfo.Tag_Discount
      ItemObj.CornerTag_Discount.Text_Percen:SetText("%")
      if type(DiscountText) == "string" and "" ~= DiscountText then
        ItemObj.CornerTag_Discount.Text_Discount:SetText(DiscountText)
      end
    elseif TagType == GoodsTag.GreatValue then
      local MultiplierText
      if WholeGoodsInfo.IsDiscount then
        MultiplierText = WholeGoodsInfo.Tag_CP_On_Sale
      end
      if nil == MultiplierText or "" == MultiplierText then
        MultiplierText = WholeGoodsInfo.Tag_CP_Original
      end
      if ItemObj.CornerTag_Multiplier.Text_Percen then
        ItemObj.CornerTag_Multiplier.Text_Percen:SetText("%")
      end
      if type(MultiplierText) == "string" and "" ~= MultiplierText then
        ItemObj.CornerTag_Multiplier:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        ItemObj.CornerTag_Multiplier.Text_Multiplier:SetText("+" .. MultiplierText)
      end
    elseif TagType == GoodsTag.Recommend and not bGoodsRedDot then
      ItemObj.CornerTag_Recommend:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      ItemObj.CornerTag_Recommend:PlayAnimation(ItemObj.CornerTag_Recommend.Common_Loop, 0, 0, UE.EUMGSequencePlayMode.Forward, 1)
    end
  end
end

function s_CSM_SUIV2_StoreUI_Util:GetRequirementText(RequirementType, RequirementParam)
  local RequirementTypeToTextIdMap = self.ParentSubModule.SubModuleConfig.RequirementTypeToTextIdMap
  local TextId = RequirementTypeToTextIdMap and RequirementTypeToTextIdMap[RequirementType]
  if nil == TextId then
    return nil
  end
  local ReqEnum = _SP.DataManager.DataEnumTypeConfig.StoreRequirementType
  
  local function GetTransText(TransID, ...)
    local Text = _SP.MultiLanguageManager:GetLanguageTransData(TransID)
    if nil == Text then
      return nil
    end
    if select("#", ...) <= 0 then
      return Text
    end
    return UE.USPFunctionLibrary.FormatText_CPP(Text, ...)
  end
  
  if RequirementType == ReqEnum.PlayerLv then
    local LevelStr = RequirementParam and RequirementParam[1]
    if nil == LevelStr then
      return nil
    end
    return GetTransText(TextId, tostring(LevelStr))
  elseif RequirementType == ReqEnum.CharacterOwned then
    return GetTransText(TextId)
  elseif RequirementType == ReqEnum.AccumulateItem then
    local ItemIdStr, CountStr
    local FirstParam = RequirementParam and RequirementParam[1]
    if nil ~= FirstParam then
      local Left, Right = string.match(tostring(FirstParam), "^([^#]+)#(.+)$")
      if nil ~= Left then
        ItemIdStr, CountStr = Left, Right
      else
        ItemIdStr = FirstParam
        CountStr = RequirementParam[2]
      end
    end
    if nil == ItemIdStr or nil == CountStr then
      return nil
    end
    local ItemId = tonumber(ItemIdStr)
    local ItemUICfg = ItemId and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, ItemId) or nil
    local ItemNameTextID = ItemUICfg and ItemUICfg.Name
    local ItemName = ItemNameTextID and _SP.MultiLanguageManager:GetLanguageTransData(ItemNameTextID) or ""
    return GetTransText(TextId, ItemName, tostring(CountStr))
  end
  return nil
end

function s_CSM_SUIV2_StoreUI_Util:OnListLoadIcon(Texture, IconWidget, bMatchSize)
  if nil == Texture or nil == IconWidget then
    return
  end
  IconWidget:SetBrushFromTexture(Texture, bMatchSize or false)
end

function s_CSM_SUIV2_StoreUI_Util:ResetRefreshTime()
  self.RefreshTime = self.DefaultRefreshTime
end

function s_CSM_SUIV2_StoreUI_Util:SetRefreshTime(RefreshTime)
  self.RefreshTime = RefreshTime or self.DefaultRefreshTime
end

function s_CSM_SUIV2_StoreUI_Util:GetItemType(ItemID)
  local PlayerDetailDataModule = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule
  local ItemType = 0
  if nil ~= PlayerDetailDataModule then
    local ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
    local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
    if not ItemTable[ItemID] then
      _SP.Logger.LogError("Item ID %d : is Error ", ItemID)
      return nil
    end
    ItemType = nil ~= ItemTableReader and ItemTableReader:GetItemTypeByID(ItemID) or 0
  end
  return ItemType
end

return s_CSM_SUIV2_StoreUI_Util
