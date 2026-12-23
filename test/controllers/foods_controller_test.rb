require "test_helper"

class FoodsControllerTest < ActionDispatch::IntegrationTest
  test "ご飯変更では直前の料理が選ばれない" do
    excluded = foods(:one)

    10.times do
      post results_path, params: { source: "change", exclude_food_id: excluded.id }
      assert_not_equal excluded.id, Result.last.food_id
    end
  end

  test "候補が除外した料理しかない場合はその料理を選ぶ" do
    only = foods(:one)
    foods(:two).destroy

    post results_path, params: { source: "change", exclude_food_id: only.id }

    assert_equal only.id, Result.last.food_id
  end

  test "通常の決定ではいずれかの料理が選ばれ読み込み画面へ進む" do
    post results_path

    result = Result.last
    assert_includes Food.pluck(:id), result.food_id
    assert_redirected_to loading_path(result.slug)
  end

  test "結果ページのご飯変更フォームに表示中の料理IDが入る" do
    result = Result.create!(slug: "testslug0001", food_id: foods(:one).id)

    get result_path(result.slug)

    assert_select "input[name=exclude_food_id][value=?]", foods(:one).id.to_s
  end
end
