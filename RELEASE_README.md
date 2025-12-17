# Rlease a variant of TMS scripts for publication

To protect the internal code used in the B1N TMS targeting pipeline, we need to release a modified version of the code with certain internal functions compiled. This README provides instructions on how to make the release version of the code.

## Request access to TMS core private code repo

The TMS core private code repo is here:

https://github.com/YeoPrivateLab/TMS_scripts_private

Please contact Ruby Kong (roo.cone@gmail.com) to grant you access to this repo.

## Fork repo

You should fork the main branch of the TMS_scripts_private repo to a new repo under YeoPrivateLab. You can name the new repo as `<Lastname><year>_<prefix>_private`, for example, `Kong2026_TMSTree_private`. I will use this example in the following instructions.

+ Click the "Fork" button on the top right corner of the TMS_scripts_private repo page. And click "Create a new fork".


+ Choose **Owner** as `YeoPrivateLab`, **Repository name** as `<Lastname><year>_<prefix>_private`. Insert enough **Description** for the new repo, e.g., "Private repo for <Lastname><year> TMS scripts". Then click "Create fork". Make sure you tick `Copy the main branch only`.

After the forking is done, you will be redirected to the new repo page:
https://github.com/YeoPrivateLab/Kong2026_TMSTree_private


## Setup remote and branch

+ Clone the forked repo to your local machine:

Go to your prefered directory on your local machine, and do git clone:

```
git clone git@github.com:YeoPrivateLab/Kong2026_TMSTree_private.git
```

+ Setup upstream remote to point to the main TMS_scripts_private repo:

```
cd Kong2026_TMSTree_private
git remote add upstream git@github.com:YeoPrivateLab/TMS_scripts_private.git
git fetch upstream
```
After that check the remote:

```
git remote -v
```
You should see something like this:

```
origin	git@github.com:YeoPrivateLab/Kong2026_TMSTree_private.git (fetch)
origin	git@github.com:YeoPrivateLab/Kong2026_TMSTree_private.git (push)
upstream	git@github.com:YeoPrivateLab/TMS_scripts_private.git (fetch)
upstream	git@github.com:YeoPrivateLab/TMS_scripts_private.git (push)
```

+ Create a develop branch for making changes:

```
git checkout -b develop
```

+ Now you are ready to make changes to the code in the `develop` branch.

## Making changes and updating forked repo

+ Please update the README files accordingly to reflect the changes made for the release version. The current README files are for private and internal use only. You need to modify the README files to make them suitable for public release. Especially the main README file under the root directory. The first section in the current README file explains why we need to compile certain internal functions before releasing the code. You should exclude that.

+ Make sure you have the following LICENSE section in the main README file under the root directory:

```
## LICENSE:
All code in this repository is governed by the RESEARCH AND DEVELOPMENT SOURCE CODE LICENSE: usage is restricted to research purposes, and redistribution or commercial use is prohibited. For more details, please refer to the LICENSE file in the root directory.

```

+ After making changes, you can commit and push the changes to your forked repo:

```
git add .
git commit -m "Your commit message"
git push origin develop
```

+ If you need to update your forked repo with the latest changes from the main TMS_scripts_private repo, you can do:

```
git checkout main
git fetch upstream
git merge upstream/main
git push origin main
```

If you also need to incorporate the latest changes into your develop branch, you can do, please be cautious of potential merge conflicts:

```
git checkout develop
git rebase main
```

## Compiling internal functions
+ Once you have made all the necessary changes to the code, you need to compile internal functions `CBIG_TMS_MSHBM_target_scalp.m` and `CBIG_TMS_M1_target_scalp.m` before releasing the code. If you have your own version of `CBIG_TMS_MSHBM_target_scalp.m` or `CBIG_TMS_M1_target_scalp.m`, please make sure you also compile your own version instead.

+ Make sure you are at the `develop` branch:

```
git checkout develop
```

+ Open MATLAB, navigate to the directory where `targeting` scripts are located. Use the following command to compile the script:

```
pcode('CBIG_TMS_MSHBM_target_scalp.m');
pcode('CBIG_TMS_M1_target_scalp.m');
```

Once the compilation is done, you will see two new files `CBIG_TMS_MSHBM_target_scalp.p` and `CBIG_TMS_M1_target_scalp.p` in the same directory. Delete the original `.m` files to protect the internal code:

```
rm CBIG_TMS_MSHBM_target_scalp.m
rm CBIG_TMS_M1_target_scalp.m
```

If you have your own version of `CBIG_TMS_MSHBM_target_scalp.m` or `CBIG_TMS_M1_target_scalp.m`, please make sure you compile and remove the original `.m` files accordingly.

You also need to delete any other internal usage files, such as the `RELEASE_README.md`.

```
rm RELEASE_README.md
```

run `git status` to make sure only the compiled file `B1N_tms_FC_target` is present. And the internal functions are removed. For example, the output of `git status` should look like this:
```
On branch develop
Changes not staged for commit:
  (use "git add/rm <file>..." to update what will be committed)
  (use "git restore <file>..." to discard changes in working directory)
	deleted:    targeting/CBIG_TMS_M1_target_scalp.m
	deleted:    targeting/CBIG_TMS_MSHBM_target_scalp.m
	deleted:    RELEASE_README.md

Untracked files:
  (use "git add <file>..." to include in what will be committed)
	targeting/CBIG_TMS_M1_target_scalp.p
	targeting/CBIG_TMS_MSHBM_target_scalp.p

no changes added to commit (use "git add" and/or "git commit -a")
```

+ Now you can add, commit, and push the changes to your forked repo:

```
git add .
git commit -m "Compiled B1N_tms_FC_target and removed internal functions"
git push origin develop
```

## Create a release branch and tag
+ Once you are satisfied with the changes in the `develop` branch, you can create a release branch from `main`:

```
git checkout main
```

If you want to include the latest changes from `main` branch into the release branch, you can do:
```
git fetch upstream
git merge upstream/main
git push origin main
```

Then you can create a release branch, e.g., `release_v1.0`:
```
git checkout -b release_v1.0
git push origin release_v1.0
```

Note that now your `release_v1.0` branch is created from the latest `main` branch. They should be the same at this point.

## Create a pull request before release

+ Go to your forked repo page on GitHub: https://github.com/YeoPrivateLab/Kong2026_TMSTree_private/tree/main

+ Go to Pull requests tab, and click on "New pull request".

+ Select the base branch as `release_v1.0` and compare branch as `develop`. Then click on "Create pull request".

+ Ask Ruby to review the PR. After the review is done, you can merge the PR.


## Release to public repo

+ Create a public repo under ThomasYeoLab named `Kong2026_TMSTree`. Select **Choose visibility** to be `Public`. Please make sure you  don't choose any LICENSE when creating the public repo. Also please make sure you include the LICENSE file from the private repo when you release the code. **THIS IS VERY IMPORTANT**.

+ Go back to your local forked private repo. Make sure you are at the `release_v1.0` branch:

```
git checkout release_v1.0
```
Then update your release branch with the latest changes:

```
git pull origin release_v1.0
```

+ Next, create a tag for the release on the `release_v1.0` branch:

```
git tag -a Kong2026_TMSTree_v1.0 -m "Release version 1.0 of Kong2026_TMSTree"
git push origin Kong2026_TMSTree_v1.0
```


+ Add a new remote to point to the public repo:

```
git remote add public-repo git@github.com:ThomasYeoLab/Kong2026_TMSTree.git
git push public-repo release_v1.0
git push public-repo Kong2026_TMSTree_v1.0
```



