local c_UMG_ActivityButtonList_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ActivityButtonList_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Toggle_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_ActivityButtonList_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_ActivityButtonList_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_ActivityButtonList_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_ActivityButtonList_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_ActivityButtonList_Base:OnShow Please override this function on Controller")
end

function c_UMG_ActivityButtonList_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_ActivityButtonList_Base:OnHidden Please override this function on Controller")
end

function c_UMG_ActivityButtonList_Base:BindEvent_Btn_Toggle_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ActivityButtonList_Base:BindEvent_Btn_Toggle_Button_OnClicked Please override this function on Controller")
end

function c_UMG_ActivityButtonList_Base:BindEvent_PaymentDue_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ActivityButtonList_Base:BindEvent_PaymentDue_Btn_Click_OnClicked Please override this function on Controller")
end

return c_UMG_ActivityButtonList_Base
