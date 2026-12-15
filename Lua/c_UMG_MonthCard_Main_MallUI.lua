local c_UMG_MonthCard_Main_MallUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MonthCard_Main_MallUI:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Store_TitleName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_RuleDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_ReceiveDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_RemainingDays = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_RemainingDaysNum = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_RemainingDaysUnit = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_TotalGainsDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_LabelSwitIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Store_PurchaseText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_Prop_Num1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_Prop_Tips1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_Prop_Num2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_Prop_Tips2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PropItemVisi1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PropItemVisi2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Store_Achievable = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:ClearData()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_MonthCard_Main_MallUI:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_MonthCard_Main_MallUI:ClearData()
  self.CardID = 0
  self.OverTime = -1
  self.DaysUpLimit = 0
  self.ChargeDays = 0
  self.CurDaysNum = -1
  self.CycleTime = 0
  self.SubStoreId = 0
end

function c_UMG_MonthCard_Main_MallUI:PreInitInfo(SubStoreId)
  local monthCardTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MonthCardTable)
  if not monthCardTable then
    return
  end
  for cardID in pairs(monthCardTable) do
    if self.SysMonthCardUI:GetMonthCardDisplayInfo(cardID) then
      self.CardID = cardID
      break
    end
  end
  self:RefreshMonthCardInfo()
end

function c_UMG_MonthCard_Main_MallUI:Init(SubStoreId)
  _SP.Logger.Log(string.format("c_UMG_MonthCard_Main_MallUI:Init(SubStoreId:%d)", SubStoreId))
  self.SubStoreId = SubStoreId
  self.SysMonthCardUI = self:GetSubModuleSystem("MonthCardUI")
  if not self.SysMonthCardUI then
    return
  end
  self:SetWidgetLuaBindingLocalizedText("Store_RemainingDaysUnit", 1010700043)
  self:SetWidgetLuaBindingLocalizedText("Store_RemainingDays", 1010700102)
  self:SetWidgetLuaBindingLocalizedText("Store_RuleDesc", 1010700103)
  self:SetWidgetLuaBindingLocalizedText("Store_ReceiveDesc", 1010700104)
  self:SetWidgetLuaBindingLocalizedText("Store_TotalGainsDesc", 1010700105)
  self:SetWidgetLuaBindingValue("Store_LabelSwitIndex", 3)
  self.ViewModel:OpenWidget("MonthCard_Main")
  self.MonthCardInfoHandle = self.SysMonthCardUI:RegisterMonthCardDisplayInfoChanged(self, self.RefreshMonthCardInfo)
  self:PreInitInfo(SubStoreId)
end

function c_UMG_MonthCard_Main_MallUI:UnInit()
  if self.MonthCardInfoHandle then
    self.SysMonthCardUI:UnRegisterMonthCardDisplayInfoChanged(self.MonthCardInfoHandle)
    self.MonthCardInfoHandle = nil
  end
  self:ClearData()
  self.ViewModel:CloseWidget("MonthCard_Main")
end

function c_UMG_MonthCard_Main_MallUI:OnClickCloseMonthCardMainUI()
  local AnimEndTime = self.WidgetBP.MonthCard_Main_Out:GetEndTime()
  self.AnimOutTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.AnimOutTimer:Bind(self, self.EndAnimOutEvent)
  self.AnimOutTimer:Start(false, AnimEndTime)
  self.WidgetBP:StopAllAnimations()
  self.WidgetBP:PlayAnimation(self.WidgetBP.MonthCard_Main_Out)
end

function c_UMG_MonthCard_Main_MallUI:EndAnimOutEvent()
  self.ViewModel:CloseWidget("MonthCard_Main")
end

function c_UMG_MonthCard_Main_MallUI:OnShow()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.WidgetBP:StopAllAnimations()
  self.WidgetBP:PlayAnimation(self.WidgetBP.MonthCard_Main_In)
end

function c_UMG_MonthCard_Main_MallUI:OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if self.AnimOutTimer then
    self.AnimOutTimer = nil
  end
end

function c_UMG_MonthCard_Main_MallUI:OnCoreTick(DeltaTime)
  self:UpdateReceivedDays(DeltaTime)
  if self.AnimOutTimer then
    self.AnimOutTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_MonthCard_Main_MallUI:RefreshMonthCardInfo()
  local CardInfo = self.SysMonthCardUI:GetMonthCardDisplayInfo(self.CardID)
  if CardInfo then
    if not CardInfo.ExpireTime or 0 == CardInfo.ExpireTime then
      self.OverTime = -1
    else
      self.OverTime = CardInfo.ExpireTime
    end
    self.DaysUpLimit = CardInfo.DaysUplimit or self.DaysUpLimit
    self.ChargeDays = CardInfo.ChargeDays or self.ChargeDays
    if self.OverTime > 0 then
      self:SetWidgetLuaBindingValue("Store_Achievable", UE.ESlateVisibility.SelfHitTestInvisible)
      self:UpdateReceivedDays()
      self.CycleTime = 10
    else
      self:SetWidgetLuaBindingValue("Store_Achievable", UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_MonthCard_Main_MallUI:UpdateReceivedDays(DeltaTime)
  if self.OverTime > 0 then
    if DeltaTime then
      self.CycleTime = self.CycleTime - DeltaTime
      if self.CycleTime > 0 then
        return
      else
        self.CycleTime = 10
      end
    end
    if not _SP.GameTimeClockSystem:IsServerTimeValid() then
      return
    end
    local CurTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
    local TimeNum = self.OverTime - CurTime
    if TimeNum > 0 then
      local T_delta = math.abs(TimeNum)
      local T_days = math.floor(T_delta / 86400)
      if self.CurDaysNum ~= T_days then
        self.CurDaysNum = T_days
        local StrDayNum = tostring(self.CurDaysNum)
        self:SetWidgetLuaBindingValue("Store_RemainingDaysNum", StrDayNum)
      end
    else
      self.CurDaysNum = 0
      self.OverTime = -1
      self.CycleTime = 0
      self:SetWidgetLuaBindingValue("Store_Achievable", UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_MonthCard_Main_MallUI:Button_Purchase_OnButtonClicked()
end

function c_UMG_MonthCard_Main_MallUI:Button_Rules_OnButtonClicked()
  self.ParentSubModule:SetMonthCardRulesUIShow(true)
end

function c_UMG_MonthCard_Main_MallUI:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

return c_UMG_MonthCard_Main_MallUI
