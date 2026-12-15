local c_UMG_Chat_Entry_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Chat_Entry_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Chat_Entry_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Chat_Entry_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Chat_Entry_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Chat_Entry_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Chat_Entry_Base:OnShow Please override this function on Controller")
end

function c_UMG_Chat_Entry_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Chat_Entry_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Chat_Entry_Base:BindEvent_Btn_Chat_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Chat_Entry_Base:BindEvent_Btn_Chat_OnClicked Please override this function on Controller")
end

return c_UMG_Chat_Entry_Base
