local c_UMG_WP_WPDD_Normal = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_WPDD_Normal:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Name = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_Tip = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SwitcherIndex_Icon = _SP.CommonDefine.WidgetLuaBindingType.int32,
    LinearColor_Entry = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Text_Desc = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.SwitcherIndex_Icon = 0
  self.EDetailDescType = self.ParentSubModule.SubModuleConfig.EDetailDescType
  self:SetWidgetLuaBindingLocalizedText("StaticText_Tip", 1910000010)
end

function c_UMG_WP_WPDD_Normal:OnUnInitialize()
  if self.MainIcon_LoadHandle then
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(self.MainIcon_LoadHandle)
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(self.SubIcon_LoadHandle)
    self.MainIcon_LoadHandle = nil
    self.SubIcon_LoadHandle = nil
  end
  if self.RelicIcon_LoadHandle then
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(self.RelicIcon_LoadHandle)
    self.RelicIcon_LoadHandle = nil
  end
  if self.CreatureIcon_LoadHandle then
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(self.CreatureIcon_LoadHandle)
    self.CreatureIcon_LoadHandle = nil
  end
end

function c_UMG_WP_WPDD_Normal:OnShow()
end

function c_UMG_WP_WPDD_Normal:OnHidden()
  if self.HyperLinkHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.HyperLinkHandle)
    self.HyperLinkHandle = nil
  end
end

function c_UMG_WP_WPDD_Normal:Open(DetailDescType, DataID)
  self.DetailDescType = DetailDescType
  if self.HyperLinkHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.HyperLinkHandle)
    self.HyperLinkHandle = nil
  end
  local LinearColorList = self.WidgetBP.UMG_Entry.Qualitybg:ToTable()
  local LinearColor = LinearColorList[1]
  local NameID = -1
  local DescID = -1
  local DescValueTbl = {}
  if DetailDescType == self.EDetailDescType.Bless then
    self:SetWidgetLuaBindingValue("SwitcherIndex_Icon", 1)
    local BlessUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterBlessTable, DataID)
    if BlessUIConfig then
      NameID = BlessUIConfig.Name
      DescID = BlessUIConfig.Desc
      DescValueTbl = BlessUIConfig.DescValue
      local MainIconID = BlessUIConfig.MainIconId
      local SubIconID = BlessUIConfig.SubIconId
      self.MainIcon_LoadHandle = _SP.UIManager.UIIconManager:SetImageByBlessMainIconID(self.WidgetBP.UMG_Entry.img_icon_Bless, MainIconID)
      self.SubIcon_LoadHandle = _SP.UIManager.UIIconManager:SetImageByBlessSubIconID(self.WidgetBP.UMG_Entry.img_Effect, SubIconID)
    end
    local BlessConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessTable, DataID)
    if BlessConfig and BlessConfig.BlessType then
      LinearColor = self.ParentSubModule:GetQualityColorByRewardName("Bless", BlessConfig.BlessType)
    end
  elseif DetailDescType == self.EDetailDescType.Relic then
    self:SetWidgetLuaBindingValue("SwitcherIndex_Icon", 0)
    local RelicUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterRelic, DataID)
    if RelicUIConfig then
      NameID = RelicUIConfig.Name
      DescID = RelicUIConfig.Desc
      DescValueTbl = RelicUIConfig.DescValue
      self.RelicIcon_LoadHandle = _SP.UIManager.UIIconManager:SetRelicImageByRelicID(self.WidgetBP.UMG_Entry.Img_Icon, DataID)
    end
    local RelicConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterRelicTable, DataID)
    if RelicConfig and RelicConfig.Quality then
      LinearColor = self.ParentSubModule:GetQualityColorByRewardName("Relic", RelicConfig.Quality)
    end
  elseif DetailDescType == self.EDetailDescType.Creature then
    self:SetWidgetLuaBindingValue("SwitcherIndex_Icon", 0)
    local WPCreatureStaticClass = require("Module/MainModule_WantedPoster/SM_WP_WantedPosterCreatureBuild/Utility/WPCreatureReader")
    local CreatureInfo = WPCreatureStaticClass.GetCreatureConfig(DataID)
    NameID = CreatureInfo.Name
    DescID = CreatureInfo.SkillDesc
    DescValueTbl = CreatureInfo.SkillDescValue
    LinearColor = WPCreatureStaticClass.GetCreatureColor(CreatureInfo.Quality)
    self.HyperLinkTbl = CreatureInfo.HyperLinkTbl
    if self.HyperLinkHandle == nil then
      self.HyperLinkHandle = _SP.DelegateEntry:RegisterCPPDelegate_String(self.WidgetBP.SPRichTextBlock_Desc.OnHyperLinkClicked, self, self.OnLinkStart)
    end
    self.CreatureIcon_LoadHandle = _SP.UIManager.UIIconManager:SetCreatureImageByCreatureID(self.WidgetBP.UMG_Entry.Img_Icon, CreatureInfo.SCGrowthID)
  end
  local DescText = _SP.MultiLanguageManager:GetLanguageTransData(DescID)
  if DescValueTbl and #DescValueTbl > 0 then
    DescText = _SP.LocalizeUtil.FormatText(DescText, table.unpack(DescValueTbl))
  end
  self:SetWidgetLuaBindingLocalizedText("Text_Name", NameID)
  self:SetWidgetLuaBindingValue("Text_Desc", DescText)
  self:SetWidgetLuaBindingValue("LinearColor_Entry", LinearColor)
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_WP_WPDD_Normal:Btn_Close_OnButtonClicked()
  self.ParentSubModule:Exit()
end

function c_UMG_WP_WPDD_Normal:OnLinkStart(DelegateID, HyperLinkContent)
  if self.DetailDescType == self.EDetailDescType.Bless then
  elseif self.DetailDescType == self.EDetailDescType.Relic then
  elseif self.DetailDescType == self.EDetailDescType.Creature then
    local AnnotationId = tonumber(HyperLinkContent)
    if AnnotationId and AnnotationId > 0 then
      local Params = {}
      Params[#Params + 1] = {ID = AnnotationId}
      _SP.SystemFunctionController:SwitchDependentGroup("AnnotationPopup", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenAnnotation", Params, false, {
        "WantedPosterRandomReward",
        "WantedPosterRewardTip",
        "WantedPosterBionicsShopUI"
      })
      return
    end
    if self.HyperLinkTbl and #self.HyperLinkTbl > 0 then
      local Temp = {}
      for k, Id in pairs(self.HyperLinkTbl) do
        local Info = {ID = Id}
        Temp[#Temp + 1] = Info
      end
      _SP.SystemFunctionController:SwitchDependentGroup("AnnotationPopup", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenAnnotation", Temp, false, {
        "WantedPosterRandomReward",
        "WantedPosterRewardTip",
        "WantedPosterBionicsShopUI"
      })
    end
  end
end

function c_UMG_WP_WPDD_Normal:OnExitKeyExecute()
  self:Btn_Close_OnButtonClicked()
end

return c_UMG_WP_WPDD_Normal
