return {
  "sadiksaifi/leader-k.nvim",
  cmd = { "LeaderK", "LeaderKAdd", "LeaderKNew" },
  keys = {
    {
      "<leader>k",
      function()
        require("leader-k").open()
      end,
      mode = { "n", "x" },
      desc = "Open the leader-k sidebar; in Visual mode, attach the selection",
    },
  },
  ---@type leader_k.Config
  opts = {
    base_url = "https://openrouter.ai/api/v1",
    model = "deepseek/deepseek-v4.1-flash-1017",
    api_key = { env = "LEADER_K_OPENROUTER_API_KEY" },
    params = {
      reasoning = { effort = "none" },
    },
  },
}
