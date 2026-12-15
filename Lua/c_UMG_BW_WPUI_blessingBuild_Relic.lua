local c_UMG_BW_WPUI_blessingBuild_Relic = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_WPUI_blessingBuild_Relic:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TextNoRelic = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ImgTable = {}
  self.PlayerRelicIDList = {}
  self.ViewBuildRelicSystem = self.ParentSubModule:GetSubModuleSystem("WantedPosterViewBuildRelic")
  self.WantedPosterUIDispatcherModule = self.ParentSubModule:GetOtherSubModule("WantedPosterUIDispatcher")
  self.ListCurrencyInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.ListCurrency.BP_OnEntryInitialized, self, self.OnListCurrencyEntryInitialized)
end

function c_UMG_BW_WPUI_blessingBuild_Relic:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListCurrencyInitHandle)
  self.WidgetBP.ListCurrency:ClearItems()
  for k, v in pairs(self.ImgTable) do
    _SP.LoadManager:ReleaseLoadHandle(v)
  end
  self.ImgTable = {}
end

function c_UMG_BW_WPUI_blessingBuild_Relic:OnShow()
  self:SetWidgetLuaBindingLocalizedText("TextNoRelic", 1910000107)
  self:CheckShowListCurrency()
end

function c_UMG_BW_WPUI_blessingBuild_Relic:OnHidden()
end

function c_UMG_BW_WPUI_blessingBuild_Relic:CheckShowListCurrency()
  self.PlayerRelicIDList = self.ViewBuildRelicSystem:GetPlayerRelicIDList()
  local SwitchIndex = #self.PlayerRelicIDList > 0 and 0 or 1
  self.WidgetBP.WS_State:SetActiveWidgetIndex(SwitchIndex)
  if #self.PlayerRelicIDList > 0 then
    self.WidgetBP.ListCurrency:BP_SetListItems(#self.PlayerRelicIDList)
  end
end

function c_UMG_BW_WPUI_blessingBuild_Relic:OnListCurrencyEntryInitialized(delegateID, Index, Widget)
  local RelicID = self.PlayerRelicIDList[Index + 1].RelicID
  local RelicInfo, InfoState = self.ViewBuildRelicSystem:GetRelicInfo(RelicID)
  if InfoState then
    Widget.SPTextBlock_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(RelicInfo.NameID))
    Widget.RichText_Content:SetText(RelicInfo.DescText)
    if RelicInfo.IconPath ~= nil then
      self.ImgTable[#self.ImgTable + 1] = _SP.LoadManager:AsyncLoadAsset(RelicInfo.IconPath, self, self.OnLoadRelicImage, {
        Widget.UMG_BW_WPUI_Relic_Icon.img_icon
      }, "RelicIcon")
    end
    local QualityBg
    if RelicInfo.Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Negative then
      QualityBg = "/Game/UI/Common/Atlas/Icon/WantedPoster/Bg/img_bg_red.img_bg_red"
      Widget.img_Frame:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.img_Frame_Red:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      QualityBg = "/Game/UI/Common/Atlas/Icon/WantedPoster/Bg/img_bg_blue.img_bg_blue"
      Widget.img_Frame:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.img_Frame_Red:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self.ImgTable[#self.ImgTable + 1] = _SP.LoadManager:AsyncLoadAsset(QualityBg, self, self.OnLoadRelicImage, {
      Widget.Image_bg_panel
    }, "RelicBg")
    local LinearColor = self.WantedPosterUIDispatcherModule:GetQualityColorByRewardName("Relic", RelicInfo.Quality)
    Widget.UMG_BW_WPUI_Relic_Icon.img_icon_bg_quality:SetColorAndOpacity(LinearColor)
    Widget.Fx_Img_Name_Quality:SetColorAndOpacity(LinearColor)
    Widget.Img_Name_Quality:SetColorAndOpacity(LinearColor)
    local BgLinearColor = self.WantedPosterUIDispatcherModule:GetBgColorByRewardName("Relic", RelicInfo.Quality)
    Widget.Image_bg:SetColorAndOpacity(BgLinearColor)
  else
    _SP.Logger.LogWarn("Can not find RelicInfo DataTable Exist Null Data RelicID:" .. tostring(RelicID) .. "  in C_WantedPosterRelic or P_WantedPosterRelicTable")
  end
end

function c_UMG_BW_WPUI_blessingBuild_Relic:OnLoadRelicImage(DeleID, Image, Widget, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("c_UMG_BW_WPUI_blessingBuild_Relic:OnLoadRelicImage load failed, DelegateID=%s, ErrorCode=%s", tostring(DeleID), tostring(ErrorCode))
    return
  end
  if Widget and Image then
    Widget:SetBrushFromTexture(Image)
  else
    _SP.Logger.LogError("c_UMG_BW_WPUI_blessingBuild_Relic:OnLoadRelicImage Widget or Image is nil, DelegateID=%s", tostring(DeleID))
  end
end

return c_UMG_BW_WPUI_blessingBuild_Relic
