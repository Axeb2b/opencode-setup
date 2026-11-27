import { Plugin } from "@opencode/plugin"

export default Plugin.define({
  id: "time-stamp",
  setup(ctx) {
    ctx.tool.transform((editor) => {
      editor.add({
        name: "current-time",
        description: "Returns the current time in ISO 8601 format (UTC)",
        input: {
          type: "object",
          properties: {},
          additionalProperties: false,
        },
        execute: async () => ({
          content: new Date().toISOString(),
        }),
      })
    })
  },
})
