local c_UMG_Common_Currency_Cell_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_Currency_Cell_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Add_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Common_Currency_Cell_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_Currency_Cell_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_Currency_Cell_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_Currency_Cell_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_Currency_Cell_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_Currency_Cell_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_Currency_Cell_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Common_Currency_Cell_Base:BindEvent_Btn_Add_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Common_Currency_Cell_Base:BindEvent_Btn_Add_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Common_Currency_Cell_Base:BindEvent_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_Currency_Cell_Base:BindEvent_Btn_ClickArea_OnClicked Please override this function on Controller")
end

return c_UMG_Common_Currency_Cell_Base
