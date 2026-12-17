"""Run every CS/AI demo in this folder."""
import demo_ad_ml
import demo_pruning
import demo_robotics

if __name__ == "__main__":
    for demo in (demo_ad_ml, demo_pruning, demo_robotics):
        print(f"\n{'=' * 70}\n{demo.__name__}\n{'=' * 70}")
        demo.main()
    print("\nAll demos passed.")
