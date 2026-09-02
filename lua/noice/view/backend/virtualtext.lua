local require = require("noice.util.lazy")

local Config = require("noice.config")
local View = require("noice.view")

---@class VirtualText: NoiceView
---@field extmark? number
---@field buf? number
---@field _delay_timer? uv_timer_t
---@diagnostic disable-next-line: undefined-field
local VirtualText = View:extend("VirtualTextView")

function VirtualText:init(opts)
  VirtualText.super.init(self, opts)
  self._delay_timer = nil
end

function VirtualText:show()
  self:hide()

  local delay = self._opts.delay or 0
  if delay > 0 then
    self._delay_timer = vim.defer_fn(function()
      self:_show_now()
      self._delay_timer = nil
    end, delay)
  else
    self:_show_now()
  end
end

function VirtualText:_show_now()
  self.buf = vim.api.nvim_get_current_buf()

  ---@type number, number
  local line, col = unpack(vim.api.nvim_win_get_cursor(0))
  line = line - 1

  if self._messages[1] then
    self.extmark = vim.api.nvim_buf_set_extmark(self.buf, Config.ns, line, col, {
      virt_text_pos = "eol",
      virt_text = { { vim.trim(self._messages[1]:content()), self._opts.hl_group or "DiagnosticVirtualTextInfo" } },
      hl_mode = "combine",
    })
  end
end

function VirtualText:hide()
  if self._delay_timer then
    self._delay_timer:close()
    self._delay_timer = nil
  end
  if self.extmark and self.buf and vim.api.nvim_buf_is_valid(self.buf) then
    vim.api.nvim_buf_del_extmark(self.buf, Config.ns, self.extmark)
  end
end

return VirtualText
