local c_UMG_HuntBillboardUI_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")

function c_UMG_HuntBillboardUI_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_HuntBillboardUI_Poster_SW_State_ActiveWidgetIndex_1 = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_HuntBillboardUI_Poster_Empty_TextBlock_NoItemTips_Text_1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HuntBillboardUI_Poster_SW_State_ActiveWidgetIndex_2 = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_HuntBillboardUI_Poster_Empty_TextBlock_NoItemTips_Text_2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HuntBillboardUI_Poster_SW_State_ActiveWidgetIndex_3 = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_HuntBillboardUI_Poster_Empty_TextBlock_NoItemTips_Text_3 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Empty_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HuntBillboardUI_Poster_Text_Time_Text_3 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HuntBillboardUI_Poster_Text_Time_Text_2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HuntBillboardUI_Poster_Text_Time_Text_1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HuntBillboardUI_Poster_WidgetSwitcher_Refreshable_ActiveWidgetIndex_1 = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_HuntBillboardUI_Poster_WidgetSwitcher_Refreshable_ActiveWidgetIndex_2 = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_HuntBillboardUI_Poster_WidgetSwitcher_Refreshable_ActiveWidgetIndex_3 = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_HuntBillboardUI_Poster_Img_Level_ColorAndOpacity_1 = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_HuntBillboardUI_Poster_Img_Level_ColorAndOpacity_2 = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_HuntBillboardUI_Poster_Img_Level_ColorAndOpacity_3 = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Detectivebook_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_BountyShop_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HuntBillboardUI_Poster_1_InputPrompt_Refresh_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HuntBillboardUI_Poster_2_InputPrompt_Refresh_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HuntBillboardUI_Poster_3_InputPrompt_Refresh_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_BountyShop_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Detectivebook_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  local HuntBillboardUIMoudle = self:GetOtherSubModule("HuntBillboardUI")
  if not HuntBillboardUIMoudle then
    _SP.Logger.LogWarn("c_UMG_HuntBillboardUI_Main: HuntBillboardUIMoudle is nil")
    return
  end
  self.PlayerDetailDataModule = HuntBillboardUIMoudle:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_HuntBillboardUI_Main: PlayerDetailDataModule is nil")
    return
  end
  self.HuntBillboardUISystem = HuntBillboardUIMoudle:GetSubModuleSystem("HuntBillboardUISystem")
  if not self.HuntBillboardUISystem then
    _SP.Logger.LogWarn("c_UMG_HuntBillboardUI_Main: HuntBillboardUISystem is nil")
    return
  end
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  if not self.ItemTableReader then
    _SP.Logger.LogWarn("c_UMG_HuntBillboardUI_Main: ItemTableReader is nil")
    return
  end
  self.Popup = self:GetOtherSubModule("Popup")
  if not self.Popup then
    _SP.Logger.LogWarn("c_UMG_HuntBillboardUI_Main: Popup is nil")
    return
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.CurrencyTypeList = {}
  self.CurrencyType = _SP.DataManager.DataEnumTypeConfig.MoneyType.BindDiamond
  local P_HuntRefreshCostConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HuntRefreshCostConfigTable)
  if P_HuntRefreshCostConfigTable then
    for i, Config in ipairs(P_HuntRefreshCostConfigTable) do
      if Config.RefreshCostMoney and #Config.RefreshCostMoney > 0 then
        self.CurrencyType = tonumber(Config.RefreshCostMoney[1]) or _SP.DataManager.DataEnumTypeConfig.MoneyType.BindDiamond
        self.CurrencyTypeList[#self.CurrencyTypeList + 1] = self.CurrencyType
        break
      end
    end
  end
  self.TimerEvent = _SP.DeclarationUtil.LuaTimerEvent()
  self.TimerEvent:Bind(self, self.UpdateTime)
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.MaxNum = 3
  self.RefreshEventBindList = {}
  self.LastSlotStateList = {}
  for Index = 1, self.MaxNum do
    local PosterWidget = self.WidgetBP["UMG_HuntBillboardUI_Poster_" .. Index]
    if not PosterWidget then
      return
    end
    self.RefreshEventBindList[#self.RefreshEventBindList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(PosterWidget.RefreshEvent, self, self.RefreshEvent, Index)
  end
  self.PosterInBindList = {}
  self.PosterInBindList[#self.PosterInBindList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.PosterInOneEvent, self, self.PosterInOneEvent)
  self.PosterInBindList[#self.PosterInBindList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.PosterInTwoEvent, self, self.PosterTwoOEvent)
  self.PosterInBindList[#self.PosterInBindList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.PosterInThreeEvent, self, self.PosterThreeEvent)
end

function c_UMG_HuntBillboardUI_Main:PosterInOneEvent()
  self.WidgetBP.UMG_HuntBillboardUI_Poster_1:PlayAnimation(self.WidgetBP.UMG_HuntBillboardUI_Poster_1.Poster_In)
end

function c_UMG_HuntBillboardUI_Main:PosterTwoOEvent()
  self.WidgetBP.UMG_HuntBillboardUI_Poster_2:PlayAnimation(self.WidgetBP.UMG_HuntBillboardUI_Poster_2.Poster_In)
end

function c_UMG_HuntBillboardUI_Main:PosterThreeEvent()
  self.WidgetBP.UMG_HuntBillboardUI_Poster_3:PlayAnimation(self.WidgetBP.UMG_HuntBillboardUI_Poster_3.Poster_In)
end

function c_UMG_HuntBillboardUI_Main:OnCoreTick(DeltaTime)
  if self.TimerEvent then
    self.TimerEvent:TickEvent(DeltaTime)
  end
end

function c_UMG_HuntBillboardUI_Main:UpdateTime()
  local IsStopTimer = true
  for i = 1, #self.HuntBoardSlots do
    if self.BoardObject:IsSlotWaitingRefresh(i) then
      IsStopTimer = false
      self:UpdateRefreshTime(i)
    end
  end
  if IsStopTimer and self.TimerEvent then
    self.TimerEvent:Reset()
  end
end

function c_UMG_HuntBillboardUI_Main:OnUnInitialize()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if self.TimerEvent then
    self.TimerEvent:UnBind()
    self.TimerEvent:Reset()
    self.TimerEvent = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  for _, value in pairs(self.RefreshEventBindList) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
  end
  self.RefreshEventBindList = {}
  for _, value in pairs(self.PosterInBindList) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
  end
  self.PosterInBindList = {}
  self.HuntBillboardUISystem = nil
  self.HuntBoardSlots = nil
  self.PlayerDetailDataModule = nil
  self.BoardObject = nil
  self.RefreshIndex = nil
  self.ItemTableReader = nil
  self.CurrencyType = nil
  self.Popup = nil
  self.CurrencyTypeList = nil
  self.LastSlotStateList = nil
end

function c_UMG_HuntBillboardUI_Main:OnShow()
  self:AddCurrencyList()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group, 1, false)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:SetWidgetLuaBindingLocalizedText("Btn_Detectivebook_UMG_InputPrompt_Txt_Key_Text", 1000001009)
end

function c_UMG_HuntBillboardUI_Main:OnInputDeviceChanged(DeviceType)
  self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group.Key_Console:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_HuntBillboardUI_Main:AddCurrencyList()
  if self.Popup then
    if self.BindCurrencyCreateHandle then
      self.Popup:UnRegisterOnCurrencyCreateFinished(self.BindCurrencyCreateHandle)
    end
    self.BindCurrencyCreateHandle = self.Popup:RegisterOnCurrencyCreateFinished(self, self.OnShowCurrencyWidget)
    self.Popup:OnCreateCurrencyWidget(self.WidgetName)
  else
    _SP.Logger.LogError("c_UMG_HuntBillboardUI_Main:OnShow Popup is nil")
  end
end

function c_UMG_HuntBillboardUI_Main:RemoveCurrencyList()
  if self.Popup and self.BindCurrencyCreateHandle then
    self.Popup:UnRegisterOnCurrencyCreateFinished(self.BindCurrencyCreateHandle)
    self.Popup:OnDestroyCreatedUserWidget(self.WidgetName)
    self.BindCurrencyCreateHandle = nil
    self.UMG_Common_CurrencyList = nil
  end
end

function c_UMG_HuntBillboardUI_Main:OnShowCurrencyWidget()
  self.UMG_Common_CurrencyList = self.Popup:OnGetCurrencyWidgetByTag(self.WidgetName)
  if not self.UMG_Common_CurrencyList then
    return
  end
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.UMG_Common_Top.Slot_Currency_2, self.WidgetBP, self.ControllerID, self.UMG_Common_CurrencyList.WidgetBP, self.UMG_Common_CurrencyList.ControllerID)
  self.Popup:GetViewModel():OpenWidgetByID(self.UMG_Common_CurrencyList.ControllerID)
  local FeatureKey = "Hunt"
  self.UMG_Common_CurrencyList:OnShowRuleBtn(FeatureKey)
  local CurrencyList = {}
  for k, v in pairs(self.CurrencyTypeList) do
    CurrencyList[k] = {
      currencyType = v,
      isShowAdd = true,
      luaObject = self,
      Callback = self.OnClickAddCoin,
      args = {Param_CoinType = v, Index = k}
    }
  end
  self.UMG_Common_CurrencyList:OnShowListCurrencyWithCallback(CurrencyList)
  if 0 == #CurrencyList then
    self.UMG_Common_CurrencyList.WidgetBP:SetVisibility(UE.ESlateVisibility.Hidden)
  else
    self.UMG_Common_CurrencyList.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_HuntBillboardUI_Main:OnClickAddCoin(ParamTab)
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_HuntBillboardUI_Main : PlayerDetailDataModule is nil")
    return
  end
  local ItemId = {}
  for i, v in ipairs(self.CurrencyTypeList) do
    ItemId[i] = self:GetOtherSubModule("ItemTableReader"):GetMoneyItemID(v)
  end
  local args = {
    ItemListIds = ItemId,
    CurClickIndex = ParamTab.Index
  }
  self.Popup:OnShowPropsTips(args)
end

function c_UMG_HuntBillboardUI_Main:OnHidden()
  self:RemoveCurrencyList()
end

function c_UMG_HuntBillboardUI_Main:InitLoadData(HuntBoardID, BoardObject)
  if not BoardObject then
    return
  end
  local SystemTextID = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntRefreshBoardTable, HuntBoardID).NameID
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetText_System(_SP.MultiLanguageManager:GetLanguageTransData(SystemTextID))
  local BtnIconPath = "/Game/UI/Common/Atlas/Sprites/MainModule/MainModule_BigWorld/BW_HuntBillboardUI/T_HuntBillboard_Icon_Bounty.T_HuntBillboard_Icon_Bounty"
  self.IconLoader:LoadIcon(BtnIconPath, self, self.OnLoadIcon, self.WidgetBP.Btn_Detectivebook, "Image_Icon")
  self.HuntBoardSlots = BoardObject:GetAllSlots()
  self.BoardObject = BoardObject
  self:SetTopConText()
  self:SetPosterConText()
end

function c_UMG_HuntBillboardUI_Main:RefreshHuntBoard(BoardObject)
  if not BoardObject then
    return
  end
  self.BoardObject = BoardObject
  self.HuntBoardSlots = BoardObject:GetAllSlots()
  local ChangedSlotMap = {}
  for i = 1, self.MaxNum do
    local HuntSlotData = self.HuntBoardSlots[i]
    if HuntSlotData then
      local LastState = self.LastSlotStateList[i]
      if LastState ~= HuntSlotData.status then
        ChangedSlotMap[i] = BoardObject:IsSlotAvailable(i)
      end
    end
  end
  for Index, _ in pairs(self.HuntBoardSlots or {}) do
    if ChangedSlotMap[Index] then
      self:PlayRefreshAnimation(Index)
    else
      self:SetPosterConText(Index)
    end
  end
end

function c_UMG_HuntBillboardUI_Main:SetTopConText()
  self.WidgetBP.UMG_Common_Rule_Cell:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1011400005))
  self.WidgetBP.UMG_Common_Top.WBP_Common_Btn_CloseGroup:WBPSetType_Static(0)
  self.WidgetBP.Btn_Detectivebook.Text_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1831100013))
  self.WidgetBP.Btn_BountyShop.Text_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1831100033))
end

function c_UMG_HuntBillboardUI_Main:OnUpdataCurCoin(CurCoinNum, LastCoinNum, MoneyType)
  self.WidgetBP.UMG_Common_Currency_Cell:WBPSetText(CurCoinNum)
end

function c_UMG_HuntBillboardUI_Main:BindEvent_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent()
  local FeatureKey = "Hunt"
  local FeatrueInfoModule = self:GetOtherSubModule("FeatureInfo")
  if FeatrueInfoModule then
    FeatrueInfoModule:ShowFeatureInfo(FeatureKey)
  end
end

function c_UMG_HuntBillboardUI_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  if self.HuntBillboardUISystem then
    self.HuntBillboardUISystem:TryExitSystem()
  end
end

function c_UMG_HuntBillboardUI_Main:BindEvent_Btn_Detectivebook_Btn_ClickArea_OnClicked()
  local MonsterHuntModule = self:GetOtherSubModule("MonsterHunt")
  if not MonsterHuntModule then
    _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_Popup: MonsterHuntModule is nil")
    return
  end
  local HuntSource = MonsterHuntModule.OpenDetectiveHandbookSource
  MonsterHuntModule:OpenDetectiveHandbook(HuntSource.Billboard)
end

function c_UMG_HuntBillboardUI_Main:BindEvent_Btn_Detectivebook_Btn_ClickArea_OnHovered()
  self.WidgetBP.Btn_Detectivebook.Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_HuntBillboardUI_Main:BindEvent_Btn_Detectivebook_Btn_ClickArea_OnUnhovered()
  self.WidgetBP.Btn_Detectivebook.Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_HuntBillboardUI_Main:BindEvent_Btn_BountyShop_Btn_ClickArea_OnClicked()
  local ShopModule = self:GetOtherSubModule("ShopModule")
  if ShopModule then
    ShopModule:OpenShop(303)
  end
end

function c_UMG_HuntBillboardUI_Main:BindEvent_Btn_BountyShop_Btn_ClickArea_OnHovered()
  self.WidgetBP.Btn_BountyShop.Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_HuntBillboardUI_Main:BindEvent_Btn_BountyShop_Btn_ClickArea_OnUnhovered()
  self.WidgetBP.Btn_BountyShop.Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_HuntBillboardUI_Main:RefreshEvent(DelegateID, Index)
  self:SetPosterConText(Index)
end

function c_UMG_HuntBillboardUI_Main:SetPosterConText(Index)
  local IsEmpty = self:CheckAllEmpty()
  self:SetWidgetLuaBindingValue("SW_State_ActiveWidgetIndex", IsEmpty and 1 or 0)
  if not IsEmpty then
    if Index then
      self:UpdateOnePoster(Index)
    else
      for i = 1, self.MaxNum do
        self:UpdateOnePoster(i)
      end
    end
  else
    self:SetWidgetLuaBindingLocalizedText("Empty_TextBlock_NoItemTips_Text", 1831100006)
    self.TimerEvent:Reset()
  end
end

function c_UMG_HuntBillboardUI_Main:UpdateOnePoster(Index)
  local PosterWidget = self.WidgetBP["UMG_HuntBillboardUI_Poster_" .. Index]
  if not PosterWidget then
    return
  end
  local HuntSlotData = self.HuntBoardSlots[Index]
  if not HuntSlotData or not self.BoardObject then
    self:SetEmptyHuntPoster(Index, PosterWidget)
    return
  end
  if self.BoardObject:IsSlotWaitingRefresh(Index) then
    self.TimerEvent:Start(true, 1)
    self:SetRefreshingHuntPoster(Index, PosterWidget)
    return
  end
  if HuntSlotData.hunt_id > 0 and self.BoardObject:IsSlotAvailable(Index) then
    self:SetNormalHuntPoster(HuntSlotData.hunt_id, Index, PosterWidget)
    return
  end
  self:SetEmptyHuntPoster(Index, PosterWidget)
end

function c_UMG_HuntBillboardUI_Main:SetEmptyHuntPoster(SlotIndex, PosterWidget)
  local ActiveWidgetName = "UMG_HuntBillboardUI_Poster_SW_State_ActiveWidgetIndex_" .. SlotIndex
  self:SetWidgetLuaBindingValue(ActiveWidgetName, 1)
  local NoItemTipsText = "UMG_HuntBillboardUI_Poster_Empty_TextBlock_NoItemTips_Text_" .. SlotIndex
  self:SetWidgetLuaBindingLocalizedText(NoItemTipsText, 1831100005)
  PosterWidget.Btn_Click:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.LastSlotStateList[SlotIndex] = ProtoCommMacroEnum.EnmHuntBoardColumnStatus.ENM_HUNT_BOARD_COLUMN_EMPTY
end

function c_UMG_HuntBillboardUI_Main:SetRefreshingHuntPoster(SlotIndex, PosterWidget)
  local ActiveWidgetName = "UMG_HuntBillboardUI_Poster_SW_State_ActiveWidgetIndex_" .. SlotIndex
  self:SetWidgetLuaBindingValue(ActiveWidgetName, 0)
  local SwitcherName = "UMG_HuntBillboardUI_Poster_WidgetSwitcher_Refreshable_ActiveWidgetIndex_" .. SlotIndex
  self:SetWidgetLuaBindingValue(SwitcherName, 1)
  self:UpdateRefreshTime(SlotIndex)
  _SP.UIManager:SetNavigationContextId(PosterWidget, 1, true)
  PosterWidget.Btn_Click:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  PosterWidget.WidgetSwitcher_Wanted:SetVisibility(UE.ESlateVisibility.Collapsed)
  PosterWidget.CanvasPanel_BillboardLight:SetVisibility(UE.ESlateVisibility.Collapsed)
  PosterWidget.Img_Level:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.LastSlotStateList[SlotIndex] = ProtoCommMacroEnum.EnmHuntBoardColumnStatus.ENM_HUNT_BOARD_COLUMN_WAIT_REFRESH
end

function c_UMG_HuntBillboardUI_Main:SetNormalHuntPoster(HuntID, SlotIndex, PosterWidget)
  local HuntData = self.HuntBillboardUISystem:GetHuntTableData(HuntID)
  if not HuntData then
    return
  end
  local ActiveWidgetName = "UMG_HuntBillboardUI_Poster_SW_State_ActiveWidgetIndex_" .. SlotIndex
  self:SetWidgetLuaBindingValue(ActiveWidgetName, 0)
  _SP.UIManager:SetNavigationContextId(PosterWidget, 0, true)
  local SwitcherName = "UMG_HuntBillboardUI_Poster_WidgetSwitcher_Refreshable_ActiveWidgetIndex_" .. SlotIndex
  self:SetWidgetLuaBindingValue(SwitcherName, 0)
  PosterWidget.Img_Level:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local DifficultyLevel = HuntData.Difficulty or 1
  local QualityIconPath = PosterWidget.QualityIconPathMap[DifficultyLevel]
  self.IconLoader:LoadIcon(QualityIconPath, self, self.OnLoadIcon, PosterWidget, "Img_Level")
  PosterWidget.CanvasPanel_BillboardLight:SetVisibility(3 == DifficultyLevel and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local TargetName = _SP.MultiLanguageManager:GetLanguageTransData(HuntData.NameID)
  PosterWidget.Text_Name_NotAccepted:SetText(TargetName)
  local HuntIconPath = HuntData.HuntIconPath
  self.IconLoader:LoadIcon(HuntIconPath, self, self.OnLoadIcon, PosterWidget, "Icon_CharArt_NotAccepted")
  self.IconLoader:LoadIcon(HuntIconPath, self, self.OnLoadIcon, PosterWidget, "Icon_CharArtBg")
  self.IconLoader:LoadIcon(HuntIconPath, self, self.OnLoadIcon, PosterWidget, "Icon_CharArt_NotAccepted_Fx", true)
  PosterWidget.Btn_Click:SetVisibility(UE.ESlateVisibility.Visible)
  PosterWidget.WidgetSwitcher_Wanted:SetVisibility(UE.ESlateVisibility.Collapsed)
  if HuntData.DecorationIsShow and (1 == HuntData.DecorationIsShow or HuntData.DecorationIsShow == true) then
    PosterWidget.Overlay_LevelBg:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    PosterWidget.Overlay_LevelBg:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.LastSlotStateList[SlotIndex] = ProtoCommMacroEnum.EnmHuntBoardColumnStatus.ENM_HUNT_BOARD_COLUMN_AVAILABLE
end

function c_UMG_HuntBillboardUI_Main:BindEvent_UMG_HuntBillboardUI_Poster_1_Btn_Click_OnClicked()
  self:GoToHuntDetailUI(1)
end

function c_UMG_HuntBillboardUI_Main:BindEvent_UMG_HuntBillboardUI_Poster_2_Btn_Click_OnClicked()
  self:GoToHuntDetailUI(2)
end

function c_UMG_HuntBillboardUI_Main:BindEvent_UMG_HuntBillboardUI_Poster_3_Btn_Click_OnClicked()
  self:GoToHuntDetailUI(3)
end

function c_UMG_HuntBillboardUI_Main:GoToHuntDetailUI(Index)
  local HuntSlotData = self.HuntBoardSlots[Index]
  if not HuntSlotData or self.BoardObject:IsSlotEmpty(Index) or self.BoardObject:IsSlotWaitingRefresh(Index) then
    return
  end
  local Data = {
    ContextType = 1,
    HuntID = HuntSlotData.hunt_id,
    HuntBoardID = self.HuntBillboardUISystem:GetHuntBoardID(),
    HuntEnterType = "1"
  }
  _SP.SystemFunctionController:SwitchDependentGroup("HuntDetailUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "HuntDetailUI", Data, false)
end

function c_UMG_HuntBillboardUI_Main:BindEvent_UMG_HuntBillboardUI_Poster_1_Btn_Refresh_ButtonClickedEvent()
  self:HandleSecondConfirm(1)
end

function c_UMG_HuntBillboardUI_Main:BindEvent_UMG_HuntBillboardUI_Poster_2_Btn_Refresh_ButtonClickedEvent()
  self:HandleSecondConfirm(2)
end

function c_UMG_HuntBillboardUI_Main:BindEvent_UMG_HuntBillboardUI_Poster_3_Btn_Refresh_ButtonClickedEvent()
  self:HandleSecondConfirm(3)
end

function c_UMG_HuntBillboardUI_Main:DoRefreshSlotData()
  if self.HuntBillboardUISystem then
    self.HuntBillboardUISystem:ReqSlotSpeedUp(self.RefreshIndex)
  end
end

function c_UMG_HuntBillboardUI_Main:HandleSecondConfirm(SlotIndex)
  local ToastID, ItemName = self:IsCanRefresh()
  if 0 ~= ToastID then
    local PopupSystem = self:GetOtherSubModule("Popup")
    if PopupSystem then
      if ItemName then
        PopupSystem:ShowToastWidgetByID(ToastID, nil, ItemName)
      else
        PopupSystem:ShowToastWidgetByID(ToastID)
      end
    end
    return
  end
  local PopUpSubModule = self:GetOtherSubModule("Popup")
  if not PopUpSubModule then
    _SP.Logger.LogFormat("c_UMG_HuntBillboardUI_Main:HandleSecondConfirm PopUpSubModule is nil")
    return
  end
  local PopSystem = PopUpSubModule:GetSubModuleSystem("PopupSystem")
  if not PopSystem then
    _SP.Logger.LogFormat("c_UMG_HuntBillboardUI_Main:HandleSecondConfirm PopSystem is nil")
    return
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
  args.content = self:GetCostTipContext()
  args.confirmCallBack = self.DoRefreshSlotData
  args.cancelCallBack = self.OnClickCancel
  args.luaObject = self
  self.RefreshIndex = SlotIndex
  PopSystem:OnOpenDialog(args)
end

function c_UMG_HuntBillboardUI_Main:OnClickCancel()
end

function c_UMG_HuntBillboardUI_Main:OnLoadIcon(TargetTexture, Widget, WidgetName, IsDynMat)
  if not TargetTexture then
    return
  end
  if Widget and WidgetName and Widget[WidgetName] then
    if not IsDynMat then
      Widget[WidgetName]:SetBrushFromTexture(TargetTexture)
    else
      local DynMat = Widget[WidgetName]:GetDynamicMaterial()
      if DynMat then
        DynMat:SetTextureParameterValue("MaskTexture", TargetTexture)
      end
    end
  end
end

function c_UMG_HuntBillboardUI_Main:CheckAllEmpty()
  for Index, _ in pairs(self.HuntBoardSlots) do
    if not self.BoardObject:IsSlotEmpty(Index) then
      return false
    end
  end
  return true
end

function c_UMG_HuntBillboardUI_Main:GetTimeFormat(seconds)
  if not seconds or seconds < 0 then
    seconds = 0
  end
  seconds = math.floor(seconds)
  local h = math.floor(seconds / 3600)
  local m = math.floor(seconds / 60) - h * 60
  local s = seconds - h * 3600 - m * 60
  local Hstr = h < 10 and "0" .. h or h
  local Mstr = m < 10 and "0" .. m or m
  local Sstr = s < 10 and "0" .. s or s
  return table.concat({
    Hstr,
    Mstr,
    Sstr
  }, ":")
end

function c_UMG_HuntBillboardUI_Main:UpdateRefreshTime(SlotIndex)
  local RefreshingText = "UMG_HuntBillboardUI_Poster_Text_Time_Text_" .. SlotIndex
  local CurTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  local RefreshTime = self.BoardObject:GetSlotRemainingTime(SlotIndex, CurTime)
  self:SetWidgetLuaBindingLocalizedText(RefreshingText, 1831100031, nil, self:GetTimeFormat(RefreshTime))
end

function c_UMG_HuntBillboardUI_Main:IsCanRefresh()
  local MaxNum = self.HuntBillboardUISystem:GetMaxRefreshCount()
  local CurCount = self.BoardObject:GetSpeedUpCount() or 0
  if MaxNum <= CurCount then
    return 1831100036, nil
  end
  local CostList = self.HuntBillboardUISystem:GetRefreshCost(CurCount + 1)
  local CostItemCount = CostList[2] or 0
  local CoinCount = _SP.NetWork:GetMoneyAmount(self.CurrencyType) or 0
  if CostItemCount > CoinCount then
    return 1010700046, nil
  end
  return 0, nil
end

function c_UMG_HuntBillboardUI_Main:GetIconPathByCurrencyType(CurrencyType)
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MoneyTable, CurrencyType)
  if Config then
    local IconPath = Config.IconPath
    if not IconPath then
      _SP.Logger.LogCfgError("C_MoneyTable", CurrencyType, "IconPath", "It_CSM_PUI_CurrencyListController:OnEntryInitialized iconPath is nil, CurrencyType=%s", tostring(CurrencyType))
    end
    return IconPath
  end
  return ""
end

function c_UMG_HuntBillboardUI_Main:GetCostTipContext()
  local CurCount = self.BoardObject:GetSpeedUpCount() or 0
  local MaxCount = self.HuntBillboardUISystem:GetMaxRefreshCount()
  local NewCount = CurCount + 1
  local CostList = self.HuntBillboardUISystem:GetRefreshCost(NewCount)
  local CostType = CostList[1] or self.CurrencyType
  local CostCount = CostList[2] or 0
  local ReduceTime = self.HuntBillboardUISystem:GetRefreshTime(NewCount)
  local ItemName = self:GetItemNameByMoneyType(CostType)
  local ParamList = {
    table.concat({ItemName, CostCount}, " x "),
    ReduceTime,
    MaxCount - CurCount,
    MaxCount
  }
  local TipContext = self:GetTextUseID(1831100035, table.unpack(ParamList))
  return TipContext
end

function c_UMG_HuntBillboardUI_Main:GetItemNameByMoneyType(CostType)
  local ItemID = self.ItemTableReader:GetItemIDByMoneyType(CostType)
  local ItemData = self:GetOtherSubModule("ItemTableReader"):GetItemInfoById(ItemID)
  if not ItemData then
    _SP.Logger.LogError("GMSystem:GMOpenCommonObtainRareItem: ItemData is nil! ItemID:%d", ItemID)
    return ""
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(ItemData.Name)
end

function c_UMG_HuntBillboardUI_Main:GetTextUseID(TextID, ...)
  local Text = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(TextID))
  for index, value in ipairs({
    ...
  }) do
    Text = string.gsub(Text, "{" .. index - 1 .. "}", tostring(value or ""))
  end
  return Text
end

function c_UMG_HuntBillboardUI_Main:OnShowPlayAnimation()
  if not self.HuntBoardSlots then
    return
  end
  for i = 1, 3 do
    local HuntSlotData = self.HuntBoardSlots[i]
    if HuntSlotData and HuntSlotData.hunt_id > 0 and self.BoardObject:IsSlotAvailable(i) then
      local PosterWidget = self.WidgetBP["UMG_HuntBillboardUI_Poster_" .. i]
      if PosterWidget then
        PosterWidget:PlayAnimation(PosterWidget.Common_In)
      end
    end
  end
end

function c_UMG_HuntBillboardUI_Main:PlayRefreshAnimation(Index)
  local HuntSlotData = self.HuntBoardSlots[Index]
  if not HuntSlotData then
    _SP.Logger.LogWarn("c_UMG_HuntBillboardUI_Main:PlayRefreshAnimation HuntSlotData is nil! Index:%d", Index)
    return
  end
  local HuntData = self.HuntBillboardUISystem:GetHuntTableData(HuntSlotData.hunt_id)
  if not HuntData then
    _SP.Logger.LogWarn("c_UMG_HuntBillboardUI_Main:PlayRefreshAnimation HuntData is nil! HuntID:%d", HuntSlotData.hunt_id)
    return
  end
  local DifficultyLevel = HuntData.Difficulty or 1
  local AnimationName = 3 == DifficultyLevel and "RefreshAnim_S" or "RefreshAnim"
  local PosterWidget = self.WidgetBP["UMG_HuntBillboardUI_Poster_" .. Index]
  if PosterWidget then
    PosterWidget.Img_Level:SetVisibility(UE.ESlateVisibility.Collapsed)
    PosterWidget:PlayAnimation(PosterWidget[AnimationName])
  end
end

return c_UMG_HuntBillboardUI_Main
