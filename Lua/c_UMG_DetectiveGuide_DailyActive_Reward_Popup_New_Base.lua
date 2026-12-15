local c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPRichText_OperateText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPRichText_OperateText_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New_Base:OnShow Please override this function on Controller")
end

function c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New_Base:OnHidden Please override this function on Controller")
end

return c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New_Base
