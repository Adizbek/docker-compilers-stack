#include <flat_map>
#include <print>
#include <ranges>
#include <string>
#include <vector>

int main() {
    std::flat_map<int, std::string> names{{2, "two"}, {1, "one"}};
    std::vector left{1, 2}, right{2, 3};
    int product = 0;

    for (auto [a, b] : std::views::zip(left, right)) {
        product += a * b;
    }

    std::println("{} {}:{} {}", __cplusplus, names.begin()->first, names.begin()->second, product);
}
