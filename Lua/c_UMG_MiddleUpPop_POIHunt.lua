local c_UMG_MiddleUpPop_POIHunt = _SP.MakeClass("Module/CommonSubModule/SubModule_MiddleUpPop/Controller/c_MiddlePopup_UIBase")

function c_UMG_MiddleUpPop_POIHunt:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SW_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.SW_Bg_ActiveWidgetIndex = 0
  self.WidgetBinding.SW_State_ActiveWidgetIndex = 0
  self.WidgetBinding.Text_Title_Text = ""
  self.WidgetBinding.Text_Content_Text = ""
end

function c_UMG_MiddleUpPop_POIHunt:OnUnInitialize()
end

function c_UMG_MiddleUpPop_POIHunt:InitData(showData)
  local POITaskID = tonumber(showData[1])
  local TaskUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable_POI, POITaskID)
  if not TaskUIConfig or not TaskUIConfig.TaskPopupType then
    _SP.Logger.LogCfgError("C_TaskTaskUITable_POI", POITaskID, "TaskPopupType", "c_UMG_MiddleUpPop_POIHunt:InitData- Get TaskPopupType Failed C_TaskTaskUITable_POI  ID:%d  Failed", POITaskID)
    return
  end
  self:SetWidgetLuaBindingLocalizedText("Text_Content_Text", TaskUIConfig.task_name)
  if TaskUIConfig.TaskPopupType == _SP.DataManager.DataEnumTypeConfig.POITaskPopupType.POI_Hunt_Battle then
    self.WidgetBinding.SW_Bg_ActiveWidgetIndex = 2
    self.WidgetBinding.SW_State_ActiveWidgetIndex = 2
    self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", 1831102103)
  elseif TaskUIConfig.TaskPopupType == _SP.DataManager.DataEnumTypeConfig.POITaskPopupType.POI_Hunt_Search then
    self.WidgetBinding.SW_Bg_ActiveWidgetIndex = 1
    self.WidgetBinding.SW_State_ActiveWidgetIndex = 1
    self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", 1831102102)
  elseif TaskUIConfig.TaskPopupType == _SP.DataManager.DataEnumTypeConfig.POITaskPopupType.POI_Hunt_Investigate then
    self.WidgetBinding.SW_Bg_ActiveWidgetIndex = 0
    self.WidgetBinding.SW_State_ActiveWidgetIndex = 0
    self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", 1831102101)
  end
end

function c_UMG_MiddleUpPop_POIHunt:OnShow()
  _SP.Logger.Log("  c_UMG_MiddleUpPop_POIHunt:OnShow")
  self.CurrentAnimationName = "Common_In"
  self.AnimationPlaying = true
end

function c_UMG_MiddleUpPop_POIHunt:OnHidden()
end

function c_UMG_MiddleUpPop_POIHunt:Common_In_OnAnimationEnd()
  self.ParentSubModule:RemoveCurPopUp()
  self.AnimationPlaying = false
  self.CurrentAnimationName = false
end

return c_UMG_MiddleUpPop_POIHunt
