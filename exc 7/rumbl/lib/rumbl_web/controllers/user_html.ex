defmodule RumblWeb.UserHTML do
  use RumblWeb, :html

  embed_templates "user_html/*"

  @doc """
  Formulário compartilhado entre new e edit.
  """
  attr :changeset, Ecto.Changeset, required: true
  attr :action, :string, required: true
  attr :submit_label, :string, default: "Save"

  def user_form(assigns) do
    ~H"""
    <.form :let={f} for={@changeset} action={@action}>
      <.input field={f[:name]} type="text" label="Name" placeholder="Name" />
      <.input field={f[:username]} type="text" label="Username" placeholder="Username" />
      <footer class="mt-4">
        <.button variant="primary">{@submit_label}</.button>
        <.button navigate={~p"/users"}>Cancel</.button>
      </footer>
    </.form>
    """
  end
end
