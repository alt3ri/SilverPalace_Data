local c_UMG_ActivityMultipleReward_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ActivityMultipleReward_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Btn_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_ActivityMultipleReward_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_ActivityMultipleReward_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_ActivityMultipleReward_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_ActivityMultipleReward_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_ActivityMultipleReward_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_ActivityMultipleReward_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_ActivityMultipleReward_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_ActivityMultipleReward_Main_Base:BindEvent_UMG_Common_Btn_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_ActivityMultipleReward_Main_Base:BindEvent_UMG_Common_Btn_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_ActivityMultipleReward_Main_Base
